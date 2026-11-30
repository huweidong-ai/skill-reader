# 开源参考实现借鉴清单 · 2026-11-30

> 配套文档：`docs/PRODUCT-STRATEGY-2026-11.md` 第 7–8 节。
> 目的：把「基于开源、不自研」从原则落成**具体到文件**的施工图——哪份代码能直接抄、
> 哪块要我们做得更好、哪块必须自己写。

---

## 1. 竞品协议结论（已逐款查证）

| 产品 | 开源 | 协议 | 平台 | 可借鉴范围 |
|---|---|---|---|---|
| **Sparrow** | ✅ | MIT | macOS + Win | **主参考实现**：编辑器内核接入、语言映射、目录树/多标签/冲突提醒交互 |
| **ZITEXT** | ✅ | Apache-2.0 | macOS + Win + Linux | 功能对标清单（大文件日志视图、Scratchpad、文本工具集） |
| AhaTxt | ❌ 闭源 | — | macOS | 仅产品参考：40+ 格式范围（docx/xlsx/pptx/drawio）、无白名单策略 |
| MMDZ | ❌ 闭源 | — | macOS | 仅产品参考：三视图切换、JSON/YAML 树 + JSONPath/JSON Pointer 导出 |
| CotEditor | ⚠️ | 代码 Apache-2.0 / 图片 CC BY-NC-ND | macOS | **图片资源不可用**（禁商用衍生），代码可读不可直接抄 |

**结论**：可直接动手的只有 **Sparrow（MIT）** 与 **ZITEXT（Apache-2.0，需保留 NOTICE）**。

---

## 2. Sparrow 借鉴清单（MIT，允许修改与商用）

仓库：`github.com/maoruibin/sparrow`（已 clone 核对，真实可用，含 `pnpm tauri dev` 开发流程）

### 2.1 可直接借鉴（前端 / Web 层，与我们 WKWebView 架构同构）

| 文件 | 借鉴内容 | 对我们的用法 |
|---|---|---|
| `src/lib/editorLanguages.ts` | 扩展名 → CodeMirror 语言包映射表（js/ts/json/yaml/toml/xml/css/scss/py/go/rs/swift/sh/sql/md/diff/ruby/perl/pascal/groovy/haskell/lua/powershell 等 30+） | **整表可参考**。我们已有 `SkillStore.classify` / `language(for:)`，把它的映射补全进我们的 `lang` 判定即可 |
| `src/components/QuickSwitcher.tsx` | 最近文件快速切换（`⌘P`） | 参考其交互，落在我们 SwiftUI 侧更快（已有 recent 机制） |
| `src/components/SearchPanel.tsx` | 面板内搜索 UI | 参考交互，搜索逻辑我们已有 `findInPage` |
| `src/components/GoToLine.tsx` | 跳行（`⌃G`） | 直接借鉴 |
| `src/components/Sidebar.tsx` | 目录树交互（右键新建/重命名/删除） | 参考交互，文件操作走 Swift 侧更安全 |
| `src/components/CsvTable.tsx` | CSV 表格视图 | 对应我们 ROADMAP 的「CSV/TSV 表格视图」，可参考其列宽/吸顶处理 |
| `src/components/UnsupportedView.tsx` | 不支持类型的降级展示 | 参考其兜底文案与交互 |
| `src/components/Icon.tsx` | 统一线性图标规范（viewBox 16×16、stroke-width 1.3、圆角端点、无填充） | **图标规范可直接沿用**，解决我们多套图标风格不一致的问题 |
| `design.md` | 布局/排版/色彩 token/图标/动效的唯一标准 | 作为我们 UI 规范的参照基线 |

### 2.2 需要借鉴思路、但我们要用 Swift 实现（不能抄 Rust）

| Sparrow 实现 | 它怎么做的 | 我们怎么做 |
|---|---|---|
| `src-tauri/src/lib.rs` `watch_files` | `notify` crate + **canonicalize 统一 macOS `/var ↔ /private/var` 软链差异**，文件删除后全量重建 watcher | Swift 侧用 `DispatchSource`/`FilePresenter` 监听；**必须做 canonicalize**——这个坑 macOS 独有，不处理会导致「保存后不刷新」 |
| `read_text_files` / `read_text_file_impl` | 批量读取 + UTF-8 容错 | 我们的 `SkillStore` 已有类似逻辑，保持现状 |
| `scan_dir` | 目录扫描返回 `FileEntry` 列表 | 已有 `SkillPathDiscovery`，不需替换 |

### 2.3 它没做好、我们要做得更好的（差异化机会）

| 环节 | Sparrow 现状 | 我们的做法 |
|---|---|---|
| **写盘原子性** | `write_text_file` 是**裸 `fs::write`**，直接覆盖，无原子性 | **写临时文件 → `rename` 原子替换**；skill 真相源绝不能因写入中断而损坏 |
| **写盘前快照** | 无 | 复用现有 `backups/config-history/` 机制，编辑前自动快照，保证 skill 可回滚 |
| **多格式渲染** | 仅 md/txt/json/log/CSV | 复用我们现有 md/py/json/yaml/toml/pdf/图片 + 补齐更多语言包 |
| **skill 语义** | 完全无 | **我们的核心**：单一真相源、跨 Agent 分发拓扑、版本 diff、快照回滚 |

### 2.4 明确不借鉴

- Sparrow 的 S3 图床上传（我们不需要联网）
- Sparrow 的 `logger.rs` 行为日志系统（我们已有自测与 Swift 日志）
- 整体 Tauri 壳（**保留我们的 SwiftUI 骨架**——换壳会连带重写护城河）

---

## 3. ZITEXT 功能对标清单（Apache-2.0）

只作**功能参考**，不抄代码（其实现语言与我们不同）。值得排期的能力：

| 能力 | 说明 | 我们的对应 |
|---|---|---|
| 大文件 / 日志查看器 | 任意大小文件只读打开、跟随增长日志、按级别着色、书签跳转、导出过滤结果 | ROADMAP 阶段 1.8「大文件/日志查看」 |
| Scratchpad | 无文件名的速记本，自动保存 | 后续可选，优先级低 |
| 文本与数据工具集 | 排序/去重/trim/反转、URL/Base64/HTML/JSON 编解码、JWT 解码、SHA-256/MD5、Unix 时间戳转换、CSV↔JSON | 属通用能力，可考虑用现成 JS 库，不自研 |
| File Compare | 与另一文件/剪贴板/磁盘已存版本对比 | **我们已有更好的**：SkillDiff 直接对比目录快照，且能接到 skill 备份版本 |
| 状态栏 | 行/列、语言模式、编码、行尾类型（LF/CRLF/Mixed） | 可借其信息组织方式，用 Swift 侧状态栏实现 |
| 原子且冲突感知的保存 | 官方文档声称，写时保留原编码 | 借鉴其「保留原编码」思路——我们的 skill 文件必须是 UTF-8，非法字符要提示而非静默损坏 |

---

## 4. 落地顺序（每步可独立验证）

| 步骤 | 内容 | 验证方式 |
|---|---|---|
| **S1** | 在 `render.html` 引入 CodeMirror 6，先只做**只读高亮**替换现有只读渲染 | 打开 md/py/json/yaml 确认高亮与现有 hljs 视觉一致，不回归 |
| **S2** | 接入 `editorLanguages.ts` 的映射表，按 `kind/lang` 加载语言包 | 各格式渲染正确；未知扩展名仍降级纯文本 |
| **S3** | 开可编辑 + `⌘S` 回写（`action:"save"` → Swift 落盘） | 编辑保存后文件内容正确、外部修改不互相覆盖 |
| **S4** | 写盘改为**原子写 + 写前快照** | 模拟写入中断，skill 真相源不损坏；快照可回滚 |
| **S5** | 文件监听：canonicalize + 外部修改检测与冲突提醒 | 外部改动同一文件能提示；macOS `/var` 路径场景不失效 |
| **S6** | diff 视图接 `@codemirror/merge`，对接 `SkillDiff` | skill 右键「与备份版本对比…」可看到逐行差异 |
| **S7** | 借 Sparrow 的 Icon 规范与 design.md 基线统一图标/间距 | 界面一致性自查 |

---

## 5. 协议与合规清单（动手前必须确认）

- [ ] 引入 CodeMirror 6（MIT）：保留版权声明与 MIT 文本 → 写进 `THIRD-PARTY-NOTICES`
- [ ] 参考/移植 Sparrow 代码（MIT）：保留其版权头与 MIT 声明；**MIT 不要求声明来源但要求保留许可文本**
- [ ] 若引用 ZITEXT 代码（Apache-2.0）：保留 LICENSE + NOTICE 文件
- [ ] **不使用** CotEditor 的图片资源（CC BY-NC-ND 禁商用衍生）
- [ ] 不用 AhaTxt / MMDZ 的任何资源（闭源）
- [ ] 发行物中附带全部第三方许可声明（我们已有 `docs/` 与 About 页可挂载点）

---

## 6. 与「推翻自己基于对方」的关系（结论）

用户设想「基于对方重构，把我们的亮点同步过去」——**方向采纳，落法调整**：

- ✅ **借壳**：通用交互与编辑器能力直接用/借鉴开源（Sparrow 为参考实现）；
- ❌ **不推倒**：skill 护城河（3048 行 Swift 数据层、125 项断言）不外包、不重写；
- 🔁 **同步到对方语言**：仅在真正做跨平台时进行（ROADMAP 阶段 4 数据层 Rust 化），
  以 125 项断言为移植验收标准，而非现在就用 Rust 重写。

一句话：**拿开源的壳，装我们自己的核。**
