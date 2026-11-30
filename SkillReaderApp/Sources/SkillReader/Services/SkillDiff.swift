import Foundation

// MARK: - Skill 版本对比引擎
//
// 用途：对比同一 skill 的两个版本（中心库 vs 备份快照、本地 vs 上游、分发前 vs 分发后），
// 产出「文件级变更 + 行级 diff」。
//
// 定位说明：这是「本地 skill 枢纽」战略下竞品做不了的能力——通用文本工具（Typora /
// AhaTxt / MMDZ）的 diff 只针对单个文本文件，不理解 skill 包结构，更不掌握单一真相源的
// 分发拓扑。本引擎只依赖 Foundation、自包含，便于数据层自测与后续 UI 接入。

enum SkillDiff {

    // MARK: - 配置

    struct Options {
        /// 超过此大小的文件只记录「二进制/过大」，不读内容（防止大文件拖慢对比）
        var maxFileBytes: Int = 2 * 1024 * 1024
        /// 超过此行数的文件降级为整段替换，避免 LCS 的 O(n·m) 内存爆炸
        var maxDiffLines: Int = 2000
        /// 对比时忽略的噪声目录/文件名
        var ignoredNames: Set<String> = [".git", ".DS_Store", "node_modules", "__pycache__", ".build"]
    }

    // MARK: - 文件快照

    struct FileSnapshot {
        var relPath: String
        /// 文本内容；nil 表示二进制或超出大小上限
        var content: String?
        var isBinary: Bool
    }

    // MARK: - 变更类型

    enum ChangeKind: String {
        case added, removed, modified, unchanged
    }

    struct LineChange {
        enum Kind: String { case context, addition, deletion }
        var kind: Kind
        var text: String
        var oldLine: Int?
        var newLine: Int?
    }

    struct FileChange {
        var path: String
        var kind: ChangeKind
        /// 仅 modified 时有值
        var lines: [LineChange]
        var additions: Int
        var deletions: Int
    }

    struct Result {
        var changes: [FileChange]

        var additions: Int { changes.reduce(0) { $0 + $1.additions } }
        var deletions: Int { changes.reduce(0) { $0 + $1.deletions } }
        var changedCount: Int { changes.filter { $0.kind != .unchanged }.count }

        func filtered(_ kinds: Set<ChangeKind>) -> [FileChange] {
            changes.filter { kinds.contains($0.kind) }
        }
    }

    // MARK: - 生成快照

    /// 递归扫描目录，生成 相对路径 → 文件快照 的字典。
    static func snapshot(directory: String, options: Options = Options()) -> [String: FileSnapshot] {
        var result: [String: FileSnapshot] = [:]
        let fm = FileManager.default
        guard let enumerator = fm.enumerator(atPath: directory) else { return result }

        while let rel = enumerator.nextObject() as? String {
            let parts = rel.components(separatedBy: "/")
            if parts.contains(where: { options.ignoredNames.contains($0) }) { continue }

            let full = (directory as NSString).appendingPathComponent(rel)
            var isDir: ObjCBool = false
            guard fm.fileExists(atPath: full, isDirectory: &isDir), !isDir.boolValue else { continue }

            let size = (try? fm.attributesOfItem(atPath: full))?[.size] as? NSNumber
            if let s = size?.intValue, s > options.maxFileBytes {
                result[rel] = FileSnapshot(relPath: rel, content: nil, isBinary: true)
                continue
            }
            guard let data = fm.contents(atPath: full) else { continue }
            if let text = String(data: data, encoding: .utf8) {
                result[rel] = FileSnapshot(relPath: rel, content: text, isBinary: false)
            } else {
                result[rel] = FileSnapshot(relPath: rel, content: nil, isBinary: true)
            }
        }
        return result
    }

    // MARK: - 对比

    static func compare(oldDir: String, newDir: String, options: Options = Options()) -> Result {
        compare(old: snapshot(directory: oldDir, options: options),
                new: snapshot(directory: newDir, options: options),
                options: options)
    }

    static func compare(old: [String: FileSnapshot],
                        new: [String: FileSnapshot],
                        options: Options = Options()) -> Result {
        let paths = Set(old.keys).union(new.keys).sorted()
        var changes: [FileChange] = []

        for path in paths {
            switch (old[path], new[path]) {
            case (nil, let n?):
                let count = n.content.flatMap { lineCount($0) } ?? 0
                changes.append(FileChange(path: path, kind: .added, lines: [],
                                          additions: count, deletions: 0))
            case (let o?, nil):
                let count = o.content.flatMap { lineCount($0) } ?? 0
                changes.append(FileChange(path: path, kind: .removed, lines: [],
                                          additions: 0, deletions: count))
            case (let o?, let n?):
                if o.content == n.content {
                    changes.append(FileChange(path: path, kind: .unchanged, lines: [],
                                              additions: 0, deletions: 0))
                } else {
                    let lines = lineDiff(old: o.content ?? "", new: n.content ?? "",
                                         maxLines: options.maxDiffLines)
                    let adds = lines.reduce(0) { $0 + ($1.kind == .addition ? 1 : 0) }
                    let dels = lines.reduce(0) { $0 + ($1.kind == .deletion ? 1 : 0) }
                    changes.append(FileChange(path: path, kind: .modified, lines: lines,
                                              additions: adds, deletions: dels))
                }
            case (nil, nil):
                break
            }
        }
        return Result(changes: changes)
    }

    // MARK: - 行级 diff（LCS）

    /// 返回逐行的 diff 序列（context / addition / deletion）。
    /// 行数超过上限时降级为「旧全删 + 新全增」，保证内存可控。
    static func lineDiff(old: String, new: String, maxLines: Int = 2000) -> [LineChange] {
        let a = lines(of: old)
        let b = lines(of: new)

        if a.count > maxLines || b.count > maxLines {
            var out: [LineChange] = []
            out += a.enumerated().map {
                LineChange(kind: .deletion, text: $0.element, oldLine: $0.offset + 1, newLine: nil)
            }
            out += b.enumerated().map {
                LineChange(kind: .addition, text: $0.element, oldLine: nil, newLine: $0.offset + 1)
            }
            return out
        }

        let n = a.count, m = b.count
        // dp[i][j] = a[i...] 与 b[j...] 的最长公共子序列长度
        // 用 Int32 将 2000×2000 的内存压到约 16MB
        var dp = Array(repeating: Array(repeating: Int32(0), count: m + 1), count: n + 1)
        for i in stride(from: n - 1, through: 0, by: -1) {
            for j in stride(from: m - 1, through: 0, by: -1) {
                if a[i] == b[j] {
                    dp[i][j] = dp[i + 1][j + 1] + 1
                } else {
                    dp[i][j] = max(dp[i + 1][j], dp[i][j + 1])
                }
            }
        }

        var out: [LineChange] = []
        var i = 0, j = 0
        while i < n && j < m {
            if a[i] == b[j] {
                out.append(LineChange(kind: .context, text: a[i], oldLine: i + 1, newLine: j + 1))
                i += 1; j += 1
            } else if dp[i + 1][j] >= dp[i][j + 1] {
                out.append(LineChange(kind: .deletion, text: a[i], oldLine: i + 1, newLine: nil))
                i += 1
            } else {
                out.append(LineChange(kind: .addition, text: b[j], oldLine: nil, newLine: j + 1))
                j += 1
            }
        }
        while i < n {
            out.append(LineChange(kind: .deletion, text: a[i], oldLine: i + 1, newLine: nil))
            i += 1
        }
        while j < m {
            out.append(LineChange(kind: .addition, text: b[j], oldLine: nil, newLine: j + 1))
            j += 1
        }
        return out
    }

    /// 按行拆分，去掉末尾换行产生的空行（"a\n" 应计为 1 行，而非 2 行）
    private static func lines(of text: String) -> [String] {
        var parts = text.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
        if parts.last == "", parts.count > 1 { parts.removeLast() }
        return parts
    }

    private static func lineCount(_ text: String) -> Int {
        lines(of: text).count
    }
}
