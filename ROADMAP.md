# 产品计划 · Roadmap

> 本文件记录 SkillReader 的定位演进与阶段目标，便于每次会话对齐「现在做到哪、下一步做什么」。
>
> **定位（2026-11-30 复核修正，详见 `docs/PRODUCT-STRATEGY-2026-11.md`）**：**本地 skill 枢纽**。
> 把散落在各 Agent 里的 skill 集中成一份可读、可比、可分发、可回滚的真相源；
> 多格式渲染是门票（让 skill 附带的任何文件就地可读），不是第一卖点。
> 修正依据：2026 年「轻量+多格式」已被 AhaTxt/MMDZ/ZITEXT/Ferrite/Sparrow 等一批免费工具填满，
> 不再是空位；SkillHub 桌面端与官方 marketplace 也在侵蚀纯 skill 查看/安装的护城河。
> 唯一无人占据且与我们强耦合的位置是「多格式 × skill 生命周期 × 单一真相源」。
> **造法（2026-11-30 补充，详见策略文档第 7 节）**：开源底座 + 自研亮点——
> 通用编辑器能力（内核/高亮/查找替换/预览）一律用成熟开源件（选定 CodeMirror 6，MIT），
> 自研只押在单一真相源、跨 Agent 分发、版本 diff、快照回滚等护城河上。
> 产品形态：好用的通用编辑器 + 内置 skill 枢纽（不是只给 skill 玩家用的小众工具）。
> 边界：可编辑（文本编辑 + 高亮 + 查找替换，写盘前自动快照），但**不做 IDE**——不引入 LSP、调试、
> 项目/工作区概念，不做云同步、重 IDE 化。
> **优先级裁决标准**：竞品/开源界做得更好的 → 用现成的、降自研优先级；依赖单一真相源与分发拓扑的 → 升优先级。
>
> **增长思路（2026-10-27）**：核心定位不变——**阅读/编辑体验 + 单一真相源安全架构**做到无可替代；
> 同时补齐分发与生态短板：零门槛安装、更多导入源、CLI、传播内容。

## 产品迭代计划（2026-10 制定）

### 阶段 0 · 分发零门槛（本周，不写核心代码，回报最大）
- [x] .dmg 打包脚本 + GitHub Actions 自动发版（本地已实测；下一步打 `v*` tag 触发首次 Release）
- [ ] 建自建 tap 仓库并发布 cask（模板见 `docs/homebrew-cask.md`）
- [x] README 强化定位叙事并更新三选一安装入口（中/英）
- [ ] 后续争取签名 + 公证，避免 Gatekeeper 拦截

### 阶段 1 · 高感知功能补齐（当前「共享」阶段收尾）
- [x] **批量共享**：右键「共享本源全部技能到中心库…」，批量导入 + 批量分发 sheet（2026-10-27）
- [x] **状态总览**：设置菜单「中心库总览…」——库内 skill → 已分发 Agent 一览，支持编辑/撤销分发/恢复原始目录，含配置快照回滚（2026-10-27）
- [x] **快照与回滚**：每次分发配置改动前自动快照到 `backups/config-history/`（保留 20 份），总览页可一键恢复；「恢复原始」撤销采纳（备份回迁，无备份则拒绝）（2026-10-27）
- [ ] **Preset 技能组合**：一组 skill 命名打包、一键启停，与单一真相源天然契合（复制/链接两种模式留给用户选）

### 阶段 1.5 · 护城河优先：skill 生命周期（P0，2026-11-30 复核重排）
> 原「多格式工作台」降级为 P1 门票能力（格式扩展本身不再是目标）。
> 依据：`docs/PRODUCT-STRATEGY-2026-11.md`。
- [x] **skill 版本 diff 引擎**：`SkillDiff.swift` 数据层完成（目录快照 + 文件级变更 + LCS 行级 diff + 大文件保护），13 项断言全过
- [ ] diff 断言并入主 `SelfTest`，并接入 UI：skill 右键「与备份版本对比…」→ 用 `@codemirror/merge` 呈现（对接 SkillDiff 数据层）
- [ ] 上游更新追踪：Git 来源 skill 拉取后生成 diff，用同一引擎呈现
- [ ] 分发拓扑可视化：中心库每个 skill → 分发到哪些 Agent、链接健康度、漂移提示
- [ ] 组合预设（Preset）一键启停（数据层已在在研改动中）

### 阶段 1.8 · 通用编辑器底座（P1，开源拿来，不自研）
> 通用能力一律采购开源成熟件，自研精力留给护城河。内核选定 CodeMirror 6（MIT，~50–200KB）。
> 采用「内核置换」而非 fork 整款开源产品：保留 SwiftUI + WKWebView 骨架，
> 复用 `window.renderSkill` / `skillReader.postMessage` 两条现成桥，改动集中在 `render.html`。
> 详细施工图见 `docs/OPEN-SOURCE-REFERENCE-2026-11.md`（含 Sparrow 借鉴清单与合规要求）。
- [ ] **S1** 引入 CodeMirror 6，先做只读高亮替换现有只读渲染（验证不回归）
- [ ] **S2** 接入 Sparrow `editorLanguages.ts` 映射表，按 `kind/lang` 加载语言包
- [ ] **S3** 开可编辑 + `⌘S` 回写（`action:"save"` → Swift 落盘）
- [ ] **S4** 写盘改**原子写**（临时文件 + rename）+ 写盘前自动快照（Sparrow 是裸 fs::write，我们做得更好）
- [ ] **S5** 文件监听：canonicalize 统一 macOS `/var ↔ /private/var` 差异 + 外部修改冲突提醒
- [ ] **S6** diff 视图接 `@codemirror/merge`，对接 `SkillDiff` 数据层
- [ ] **S7** 借 Sparrow 的 Icon 规范（16×16 / stroke 1.3）与 design.md 基线统一视觉
- [ ] 结构化 JSON/YAML 树视图（配置类 skill）—— 参考 MMDZ 的 JSONPath / JSON Pointer 导出
- [ ] CSV/TSV 表格视图（数据类 skill）—— 参考 Sparrow `CsvTable.tsx`
- [ ] 大文件 / 日志查看（日志类 skill）—— 对标 ZITEXT 大文件日志查看器
- [ ] 命令面板 ⌘K + Quick Open；文件关联 / Finder「打开方式」直达
- [ ] 合规：写 `THIRD-PARTY-NOTICES`（含 CodeMirror MIT、Sparrow MIT）；不用 CotEditor 图片资源
- [ ] 保持边界：可编辑但不做 IDE——不引入 LSP/调试/项目概念，无云同步

### 阶段 2 · 市场与导入（原 SkillHub 阶段）
- [ ] 导入源：Git 仓库 / 本地文件夹 / .zip 归档
- [ ] SkillHub 市场接入：浏览、搜索、安装/更新/卸载
- [ ] 更新追踪：Git 来源 skill 检查上游更新、diff 对比（发挥阅读器优势：diff 用渲染视图呈现）

### 阶段 3 · CLI 与 Agent 自管
- [ ] `skillreader` CLI：`list / install / remove / sync`，支持 `--json`，与桌面端共享数据层
- [ ] 内置 `manage-skills` 技能：让 Agent 经 CLI 自主装卸并汇报

### 阶段 4 · 跨平台路径（分层渐进，不推倒重来）
> 阅读层（render.html，Web 技术）几乎零成本跨平台；数据层（文件 IO + symlink）逻辑可移植、平台细节需适配；UI 壳（SwiftUI）仅 macOS。

- [ ] **4a 苹果生态（1-2 周）**：SwiftUI 编译 iPad/Catalyst 阅读器版；Agent 目录探测做成可注入配置
- [ ] **4b Tauri 阅读器子集（1-2 月）**：UI 壳换 Tauri 2，`render.html` 直接复用；先做**只读**（扫描 Agent 目录 + 渲染阅读 + 搜索），绕开 Windows symlink 坑
- [ ] **4c 数据层移植**：中心库/分发引擎用 Rust 重写——macOS/Linux 用 symlink，Windows 用 junction/copy 回退（copy 模式需明示「同步副本」语义）；Swift 数据层 109 项自测断言作为移植验收标准
- [ ] **4d 跨平台 CLI**：Rust 实现（与 4c 同库），天然三平台并覆盖 WSL 场景

### 贯穿 · 传播
- [ ] 1-2 分钟演示视频（YouTube/B 站）
- [ ] 双语 CHANGELOG、release notes 规范化
- [ ] 关注 Trendshift / GitHub Trending 投放节奏（发版集中在工作日白天）

## 定位演进

1. **阅读器（已完成）**：本地 skill 包浏览与 Markdown 渲染阅读。
2. **管理器 · 共享 skills（当前阶段）**：在「阅读」之上，让纳入管理的 skill 在多个 Agent 之间共享。
3. **轻量多格式文本工作台 + skill 管理内核（2026-11-30 确立）**：
   从「只读 skill」泛化为「多格式文本打开即看」。后被复核发现「轻量+多格式」已非空位。
4. **本地 skill 枢纽（2026-11-30 复核修正，当前推进）**：
   主轴改为 skill 生命周期与单一真相源，多格式降级为门票能力。
   依据：轻量多格式赛道已被 5+ 免费工具填满；SkillHub 与官方 marketplace 侵蚀纯 skill 查看/安装；
   唯有「多格式 × skill 生命周期 × 单一真相源」无人占据且与本架构强耦合。
5. **管理器 · SkillHub 接入（后续）**：接入 skill 市场，支持 skills 的卸载 / 安装 / 更新 / 新增。
   （注：市场只是订阅源之一，不再作为独立阶段目标；护城河在本地枢纽与分发拓扑。）

---

## 当前阶段：Agent 之间共享 skills

### 架构决策（2026-08-25 确定）

选定 **B 模式：彻底单一真相源（single source of truth）**。

- 纳入某 Agent 时（`adoptAgentToLibrary`），把它所有真实 skill **导入中心库** `~/.agent/library`，
  并把该 Agent 目录里的真实文件夹 **替换为指向中心库的 symlink**。
  于是来源 Agent 自己、以及分发到的其它 Agent，**全部指向同一份文件**——改一处、全局生效。
- 中心库条目命名 `<ownerAgentId>__<skillName>`（如 `claude-code__ego-browser`）：
  跨 Agent 同名 skill 互不覆盖，各自独立分发。（已验证：你机器上 `ego-browser` 同时存在于 workbuddy 与 qoderwork，会分别成为 `workbuddy__ego-browser` / `qoderwork__ego-browser`。）
- 分发到目标 Agent 的链接名仍是**干净 skill 名**（`ego-browser`），对 Agent 透明、不污染目录。
- 采纳前，Agent 原真实目录整体移动到 `~/.agent/backups/<agentId>/` **可恢复，绝不删除**。
- sync 清理时**保留 owner 自己的采纳链接**（指向 `library/<owner>__…`），避免重新同步后丢来源 Agent 的 skills。

> 备选 A（来源 Agent 留原样、中心库仅作对外分享副本）被否决：A 下「改中心库」来源 Agent 不生效、改来源中心库不生效，存在两份漂移。
> B 更「互通」，代价是来源 Agent 目录不再是普通目录（均为 symlink）。此代价已确认接受。

### 已具备的能力

- **Agent 注册与挂载**：各 Agent 的 skills 目录通过 `~/.agent/skills/<agent-id>` 符号链接聚合，阅读器统一扫描、一处可读所有 Agent 的技能。
- **中心库 + 配置**：`~/.agent/library` 为唯一真相源；`~/.agent/distribute.json` 记录「canonical → 目标 Agent 列表」。
- **符号链接分发引擎 `SkillDistributor`**：
  - `adopt`：纳入即共享，真实目录 → 中心库 + symlink（带备份，幂等）。
  - `sync`：按配置把 canonical 分发给目标 Agent 的 skills 目录（干净链接名）；owner 采纳链接不被清理。
  - `importToLibrary`：任意 root 的 skill 以 canonical 命名导入中心库。
- **安全清理**：只清理「自己建的、指向中心库」的链接，绝不覆盖/删除各 Agent 自装的 skill（纯文件 IO，不 spawn 进程）。
- **UI 闭环**：右键某 skill →「复制到中心库并分发…」→ 勾选目标 Agent → 保存生效；顶栏「同步」按钮随时重建；启动自动 `syncAll` + 对已经纳入的 Agent 自动 `adopt`。
- **自测保障**：数据层 92 项断言，含 B 模式采纳、跨 Agent 去重、owner 链接保留、分发干净链接名等。

### 把「共享」做成流畅产品能力（待完善）

- [x] **冲突策略（B 模式）**：`<owner>__<skill>` 命名去重，跨 Agent 同名独立分发。
- [x] **单一真相源（B 模式）**：纳入即共享，所有 Agent 指向同一份。
- [ ] **批量共享**：选中某 Agent 的全部 skills，一键进中心库并分发；
- [ ] **状态总览**：中心库里有哪些 skill、各自共享给了哪些 Agent，一处可见、可撤销；

---

## 后续阶段：SkillHub 接入

- **SkillHub 接入**：从 skill 市场直接安装 / 更新 / 卸载 skills；
- 本阶段暂不动，先夯实「共享」再做市场
