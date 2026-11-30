# 产品战略复核与迭代规划 · 2026-11-30

> 本文是对 2026-11-30 早些时候确立的「轻量多格式文本工作台 + skill 管理内核」定位的**复核与修正**。
> 结论：方向要保留，但**主轴与主次关系必须调整**——多格式是门票，不是护城河；
> 本地 skill 枢纽才是唯一无人占据、且与我们既有架构强耦合的位置。
> 调研方式：桌面端源码核查 + 2026-11 公开竞品与生态资料检索。

---

## 1. 为什么要复核

上次定位基于一个判断：**「Notepad++ 无 Mac 版、Typora 仅 md，Mac 上轻量+多格式是空位」**。
这个判断在两个产品的坐标系里成立，但放到 2026 年的完整市场里**已经不成立**。继续按原定位投入，
等于用我们最弱的能力（通用格式覆盖）去打一场别人已经打完的仗。

---

## 2. 调研发现

### 2.1 「轻量多格式」已是红海，不是空位

2026 年集中出现了一批免费、开源、Tauri/Rust 构建的轻量工具，全部满足「秒开、本地优先、无账号、体积小」：

| 产品 | 体积 / 启动 | 格式能力 | 与我们重合的部分 |
|---|---|---|---|
| **AhaTxt** | 9 MB，双击即看 | 40+ 格式，Word/Excel/PPT/CSV 真表格/代码高亮/drawio/PDF/图片，几万行滚动流畅 | 高，且比我们广 |
| **MMDZ** | 11.3 MB，免费 | 143 语言高亮、JSON/YAML 可折叠树 + 搜索、**任意两文件 diff**、三视图 | 高，diff 尤其重合 |
| **ZITEXT** | <300ms 启动 | 60+ 语言、JSON/XML/YAML 格式化校验、大日志查看、正则搜索 | 高 |
| **Ferrite** | 16 MB | 100+ 语言、JSON/YAML/TOML 层级视图、CSV/TSV 表格、Mermaid、分屏 | 高 |
| **Sparrow** | <10 MB，开源 | md + txt/json/log/CSV 表格视图、CodeMirror 6、文件关联 | 高 |
| **SoloMD** | ~30 MB，MIT | Typora 式写作 + 9 格式导出 + 同步 + 本地 AI + MCP | 中（写作向） |
| **Typora / iA Writer / CotEditor** | 老牌 | Typora 仅 md 但体验标杆；iA Writer 写作向；CotEditor 开源纯文本 | 中 |

**结论**：我们在「格式数量、启动速度、体积、文本编辑体验」这四个维度上，没有任何一项能领先这批产品。
把「多格式轻量」当第一卖点，是拿短板打别人的长板。

### 2.2 「skill 管理」护城河也在变浅

- `SkillHub.club` 已推出桌面客户端：一键安装 skill 到 Claude Code、本地管理收藏、mac/Win/Linux 三平台；
- Claude Code 官方提供 plugin marketplace；
- SKILL.md 已成为 14+ Agent 兼容的开放标准（含 OpenAI Codex CLI、Gemini CLI）。

**结论**：「我有 skill 管理、别人没有」这句话的有效期正在缩短。单纯做「skill 查看器 / 安装器」同样会被平台化吸收。

### 2.3 真正的空位：多格式 × skill 生命周期 × 单一真相源

把上面两条交叉来看，市场出现一个清晰的空白格：

- **纯文本工具**（AhaTxt/MMDZ/ZITEXT…）：不懂 skill，不理解 skill 包结构，更不掌握跨 Agent 分发拓扑；
- **skill 市场/安装器**（SkillHub/官方 marketplace）：只管发现与安装，不管用户本机**已有** skill 的阅读、
  版本比较、更新追踪、回滚与跨 Agent 分发。

**没有任何一款产品把「本机所有 Agent 的 skill 当成一个可读、可比、可分发、可回滚的本地枢纽」来做。**
而这恰好是我们已经建成、且别人短期难以复制的部分：

- `~/.agent/library` 单一真相源 + symlink 分发引擎（改一处全局生效）；
- 12 个 Agent 自动探测、自定义挂载；
- 采纳前备份、配置快照（最近 20 份）与一键回滚；
- 中心库总览：每个 skill → 已分发到哪些 Agent，可撤销、可恢复原始目录。

---

## 3. 战略修正：主轴与主次对调

| | 旧定位（2026-11-30 早） | 新定位（本次复核） |
|---|---|---|
| 主轴 | 轻量多格式文本工作台 | **本地 skill 枢纽** |
| skill 的角色 | 内核加分项 | **主轴本身**：阅读 / 比较 / 分发 / 生命周期 |
| 多格式的角色 | 第一支柱、对标 Notepad++ | **支撑能力 / 门票**：skill 附带的任何文件都能就地读、就地查 |
| 主要对手 | Notepad++、Typora | 无直接对手；最接近的是 SkillHub 桌面端，但它没有本地枢纽与分发拓扑 |

**一句话定位**：
> SkillReader 是本地优先的 skill 枢纽——把散落在各 Agent 里的 skill 集中成一份可读、可比、可分发、
> 可回滚的真相源；多格式渲染只是让每份 skill 附带的文档、脚本、配置都能就地查看。

### 优先级判断标准（此后所有需求用这一条裁决）

> **若某功能竞品做起来比我们容易 → 降优先级；**
> **若某功能依赖我们的单一真相源与分发拓扑 → 升优先级。**

按此标准重排：

- **P0（护城河，竞品做不了）**：skill 版本 diff、上游更新追踪、快照对比、跨 Agent 分发状态可视化、
  组合预设（Preset）。
- **P1（体验门票，不做会输）**：结构化 JSON/YAML 树视图、CSV/TSV 表格视图、大文件/日志查看、
  命令面板（⌘K）、Quick Open、文件关联 / Finder「打开方式」。
- **P2（维持存在感，不投入主力）**：更多格式扩展、订阅源接入、签名公证、Homebrew tap 收尾。

---

## 4. 迭代规划（按新优先级）

### P0.1 · skill 版本 diff 引擎 —— 本轮已落地数据层

**价值**：SkillHub 和纯文本工具都没有「同一 skill 两个版本的结构化对比」。我们的 diff 天然结合
单一真相源（中心库 vs 备份快照、本地 vs 上游、分发前 vs 分发后），是竞品无法复制的场景。

**已完成**：
- 新增 `Sources/SkillReader/Services/SkillDiff.swift`（纯 Foundation、自包含）。
- 能力：目录递归快照（忽略 `.git`/`.DS_Store`/`node_modules` 等噪声）、文件级变更
  （added / removed / modified / unchanged）、基于 LCS 的行级 diff（context / addition / deletion）、
  大文件保护（>2MB 只读元数据、>2000 行降级为整段替换，避免内存爆炸）、变更过滤与统计。
- 验证：独立编译 + 13 项断言全过（含尾随换行行数修正、LCS 公共行保留、超大文件降级）。

**待接入（下一步）**：
1. 把 `SkillDiff.run()` 风格的断言并入主 `SelfTest`（本轮未动 `SelfTest.swift`，因该文件有在研未提交改动）；
2. UI：在 skill 右键菜单加「与备份版本对比…」，复用 `render.html` 的 diff 渲染视图；
3. 上游更新追踪：Git 来源 skill 拉取后生成 diff，用同一引擎呈现。

### P0.2 · 分发拓扑可视化
中心库每个 skill → 分发到哪些 Agent、链接是否完好、是否偏离真相源，一屏可见。
扩展现有「中心库总览」，增加链接健康度与漂移提示。

### P0.3 · 组合预设（Preset）
`SkillDistributor.Preset` 数据层已在你的在研改动中出现；补齐一键启停、跨 Agent 批量切换。

### P1 · 体验门票（拣选，不贪多）
只挑 skill 场景真正高频用到的：结构化 JSON/YAML 树视图（配置类 skill）、CSV 表格（数据类 skill）、
大文件查看（日志类 skill）、⌘K 命令面板、文件关联。格式扩展本身不再是目标。

### P2 · 分发与生态
Homebrew tap 发布、签名公证、更多订阅源。维持现状即可，不占主力开发时间。

---

## 5. 本轮边界与协作约定

- 工作区存在一批未提交的在研改动（`SkillHubService.swift`、`ManagementView.swift`、
  `render.html` 主题改版等）。本轮**完全未触碰**这些文件；新增的 `SkillDiff.swift` 是独立文件。
- 因此本轮提交只含：本文、ROADMAP 定位修正、`SkillDiff.swift`。
- 主工程 `swift build` 在本环境受 SPM manifest 沙箱限制（既有的环境限制，与本轮改动无关）；
  `SkillDiff.swift` 已通过独立 `swiftc` 编译与全断言验证。

---

## 6. 复核触发条件

出现以下任一情况时，重新复核本文结论：
1. 某文本工具开始提供「跨 Agent skill 分发 / 单一真相源」能力；
2. SkillHub 或官方 marketplace 提供本地已有 skill 的版本对比与回滚；
3. 我们的分发拓扑被平台原生能力替代（如 Agent 官方支持跨工具 skill 同步）。

---

## 7. 补充修订（同日·方法论层）：开源底座 + 自研亮点

> 本节是对第 3 节「做什么」的补充——回答「怎么造最省力」。
> 上一节把多格式判为红海、降为门票，推导是「不该把它当卖点」；
> 本次修订补全另一半推导：**正因为是红海，成熟开源实现才唾手可得，通用能力一律采购、绝不自研。**
> 目标产品形态也随之明确：**一款好用的通用编辑器 + 内置 skill 枢纽**，而不是只给 skill 玩家用的小众工具。
> 这样既「自己天天愿意用」，也「别人拿去就能用」。

### 7.1 三层分工（self-build vs buy 的硬边界）

| 层 | 内容 | 来源 | 理由 |
|---|---|---|---|
| **亮点层** | 单一真相源、跨 Agent 分发、版本 diff、快照回滚、分发拓扑、Preset | **全部自研** | 唯一无人占据、与既有架构强耦合、竞品无法复制 |
| **通用体验层** | 多格式高亮、查找替换、Markdown 预览/所见即所得、大文件查看、命令面板 | **开源组件拼装** | 成熟实现免费可用，自研纯属浪费 |
| **底座层** | 编辑内核（语法解析、行号、多光标、undo、diff 算法） | **开源拿来** | 工程量大且无差异化，是最典型的「马蹄铁」 |

判断标准一句话：**竞品/开源界做得更好的 → 直接拿来；只有我们能做、且是我们存在理由的 → 全力自研。**

### 7.2 开源内核选型（已调研，拍板 CodeMirror 6）

| 候选 | 协议 | 体积 | 集成方式 | 结论 |
|---|---|---|---|---|
| **CodeMirror 6** | MIT | ~50–200 KB，模块化 | Lezer 增量解析、`@codemirror/merge` 内置 diff、`@codemirror/lang-*` 覆盖主流语言 | **选定**：轻量、可嵌入 WKWebView、diff 与我们的 SkillDiff 天然衔接 |
| Monaco | MIT | 1.5–5 MB | VS Code 内核，内置 LSP/TS 服务 | 过重，与「轻量」定位冲突；ZITEXT 用它但我们不必照搬 |
| ProseMirror / TipTap | MIT | 中 | 富文本方向 | 适合所见即所得文档，可作后续「写作视图」备选，非编辑内核 |
| 老牌 Web 编辑器（Ace 等） | BSD/MIT | 中 | 成熟但社区衰退 | 不优先 |

竞品佐证：Sparrow 已用 CodeMirror 6；ZITEXT 用 Rust+Tauri+Monaco 且开源（Apache-2.0），
其 File Compare / JSON / XML / YAML 工具证明「通用编辑器能力商品化」——进一步支持「采购而非自研」。

### 7.3 关键技术决策：内核置换，而非 fork 整款开源产品

**不 fork ZITEXT / CotEditor 整款应用，只在现有骨架上置换编辑内核。**

理由：
- fork 整款产品 = 把已建成的 skill 管理、单一真相源、跨 Agent 分发、快照机制全部推倒重写，是最大的浪费；
- 用户原则「细节放到亮点上」要求保留既有成果，只把通用短板换成开源成熟件；
- 现有架构已有两条现成桥：`window.renderSkill(json)`（Swift → Web 注入）与
  `skillReader.postMessage`（Web → Swift 回传），且已有 `sourceMode` 入口——换内核改动集中在 `render.html` 一处。

落地四步（改动由小到大，每步可独立验证）：
1. **保留骨架**：SwiftUI + WKWebView + skill 数据层不动；
2. **挂 CodeMirror**：在 `render.html` 内嵌 CodeMirror 6，替换只读渲染为可编辑视图，
   按 `kind/lang` 加载对应语言包；
3. **save 回写**：新增 `action: "save"` 消息，经 `skillReader.postMessage` 把编辑内容回传 Swift 落盘
   （保留快照/备份机制，编辑前自动快照）；
4. **叠加亮点**：diff 视图用 `@codemirror/merge` 呈现（对接 `SkillDiff` 数据层），
   skill 上下文（属于哪个 Agent、分发状态、备份版本）作为侧栏信息注入 Web 层。

### 7.4 边界更新（对第 3 节的修正）

原边界「只预览不编辑、不做代码编辑」在本节修订为：
- **可编辑，但不做 IDE**：提供文本编辑 + 语法高亮 + 查找替换，不引入 LSP、调试、项目/工作区概念；
- **编辑守门**：任何写盘前自动快照（复用现有 config-history 机制），保证 skill 真相源可回滚；
- **定位不漂移**：编辑器是「壳」与「门票」，skill 枢纽仍是「核」与「护城河」。

### 7.5 新增待办（并入 ROADMAP 阶段 1.5 / 1.8）

- [ ] 阶段 1.8：验证 CodeMirror 6 在现有 `render.html` 的集成可行性（最小 demo，不动主分支功能）
- [ ] 阶段 1.8：save 回写链路 + 编辑前快照
- [ ] 阶段 1.5：diff 视图接 `@codemirror/merge`，对接 `SkillDiff` 数据层

---

## 8. 补充修订（同日·第三轮）：竞品协议核实与「fork 到底值不值」

> 触发问题：用户提出「别人优秀就重构推翻自己，基于对方改，把我们的亮点同步过去」。
> 结论：**方向对（借壳留核），但「推翻自己」这一步不成立。**
> 核实后发现：竞品里只有 2 款真正开源可 fork，而 fork 的代价远大于收益。

### 8.1 协议核实结果（逐款查证，非印象）

| 产品 | 是否开源 | 协议 | 平台 | 技术栈 | 能否 fork |
|---|---|---|---|---|---|
| **Sparrow** | ✅ 开源 | **MIT** | macOS + Windows | Tauri 2 + React 19 + CodeMirror 6 + markdown-it，Rust 后端 38 command，<10MB | **可以**（最合适） |
| **ZITEXT** | ✅ 开源 | **Apache-2.0** | macOS + Win + Linux | Tauri v2 + React 19 + Monaco + Vite | **可以**（但 Monaco 过重） |
| AhaTxt | ❌ 闭源商业 | — | 仅 macOS | Tauri 2 + Rust + React + CodeMirror | 不可，只能当产品参考 |
| MMDZ | ❌ 闭源商业 | — | 仅 macOS | 未公开 | 不可，要邮箱换下载链接 |
| CotEditor | ⚠️ 受限 | 代码 Apache-2.0 / **图片 CC BY-NC-ND** | macOS | Swift + Cocoa + Tree-sitter | 代码可，**图片不可**（禁商用衍生） |

补充事实：
- AhaTxt 官网明确「付费授权即将上线」，无任何源码链接 → 是产品，不是可 fork 的代码；
- Sparrow 仓库真实可用，含 `pnpm tauri dev` 本地开发流程与 CI 发版，MIT 允许自由修改与商用；
- ZITEXT 仓库真实可用，含 NOTICE 文件与 SECURITY.md，Apache-2.0 允许 fork 与商用（保留 NOTICE）。

### 8.2 为什么「推翻自己基于对方」不划算（成本账）

我们的护城河是**纯 Swift 的数据层**（3048 行：`SkillDistributor` / `SkillStore` / `SkillDiff` / `SkillPathDiscovery` /
`Frontmatter` + 125 项自测断言），其中包含**任何开源项目都不带、fork 过来也得不到**的东西：

- `~/.agent/library` 单一真相源 + symlink 分发引擎（改一处全局生效）；
- 12 个 Agent 自动探测与自定义挂载；
- 采纳前备份、配置快照（最近 20 份）、一键回滚；
- 中心库总览：每个 skill → 已分发到哪些 Agent，可撤销、可恢复原始目录。

而开源项目带来的**恰好是我们最不缺的部分**——编辑器能力（高亮 / 多光标 / undo / 查找替换 / diff 算法 /
目录树 / 多标签 / 冲突提醒）已经在 CodeMirror 6 + Sparrow / ZITEXT 里被解决得很彻底。

三��路径对比：

| 路径 | 得到什么 | 付出什么 | 结论 |
|---|---|---|---|
| **A 内核置换**（推荐） | 完整编辑能力 | 改 `render.html` 一处 + save 回写 | ✅ 资产零损耗，125 项断言继续有效 |
| B fork Sparrow | 完整编辑器 + MIT 可自由改 | Swift 数据层 → Rust 重写，symlink 逻辑重做，125 项断言作废 | ⚠️ 数月工作量，风险高 |
| C fork ZITEXT | 功能最全 + 三平台 | 同 B + Monaco 1.5MB 与轻量定位冲突 | ❌ 最不划算 |

**核心判断**：fork 的价值来自「拿到我们没有的通用能力」；但通用能力**用 CodeMirror 6 直接拿即可**，
无需付出「重写护城河」的成本。**借壳可以，推倒重建不行。**

### 8.3 「把我们的亮点同步到对方语言」的正确落法

用户「基于对方的语言把我们的亮点同步过去」的意图正确，但应分层落地：

- **通用交互层 → 借鉴 Sparrow（MIT）**：目录树 / 多标签 / 状态恢复 / 外部修改冲突提醒 /
  `⌘E` 读写切换等交互逻辑，可直接读它的源码取经（MIT 允许），甚至照搬部分 Rust 实现；
- **skill 护城河层 → 保留 Swift**：symlink 分发 / 快照 / diff 继续用 Swift 实现，
  通过已有的 `window.renderSkill` / `skillReader.postMessage` 桥与 Web 层互通；
- 若未来确需跨平台 → 走 ROADMAP 阶段 4 的「数据层 Rust 化」，用 125 项断言作为移植验收标准，
  而不是直接 fork 一个通用编辑器再补 skill 功能。

### 8.4 采纳决定

> **决策（2026-11-30）**：采纳路径 A（内核置换），CodeMirror 6 为编辑内核；
> 以 Sparrow 为「通用交互参考实现」（MIT，可读可借鉴），ZITEXT 为「功能对标清单」。
> 明确否决「fork 整款产品 + 重写 skill 数据层」——护城河不外包。

这样既满足「不自研通用能力」，又满足「亮点细节自己掌握」，且不牺牲已有的 3048 行数据层资产。
