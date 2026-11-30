# Skill Reader · Skill Reader & Manager

[🇨🇳 中文](README.md) · [🇺🇸 English](README.en.md)

> **Positioning (established 2026-11-30)**: a local-first **lightweight multi-format text workbench with a skill management core** on Mac —
> open-and-read across formats (md / code / json / yaml / pdf / images), while managing your AI agents' skills.
> It fills the "lightweight + multi-format" gap on Mac: Notepad++ has no Mac build, Typora is md-only,
> and cross-agent skill sharing is a capability neither offers.
> **Boundary**: reading / quick look / management — no code editing, no cloud sync, no project concept, no IDE bloat.

A local-first **skill package reader and manager**: browse your local skill libraries
(`SKILL.md` + `references/` + `scripts/`) with rendered Markdown, and share managed skills
across multiple Agents (Claude Code / OpenClaw / WorkBuddy …).

A native macOS desktop app (SwiftUI + WKWebView). Double-click to launch — no browser or backend service needed.

## Why it exists

Every AI Agent accumulates "skills" — folders containing a `SKILL.md` plus
`references/` (docs), `scripts/`, and `assets/` (templates).
`SKILL.md` is an operation manual written *for the Agent*: only its description stays in context,
and the full body loads on trigger (progressive disclosure). To improve a skill and keep your Agent from
going astray, you need to read it — but in practice:

- **Buried deep**: skills live inside Agents' nested hidden directories (`~/.claude/skills`, `~/.workbuddy/skills`…). Previewing or editing one means hunting it down first.
- **Unreadable**: `cat` in a terminal gives you raw Markdown — frontmatter, outline, and code blocks mashed together.
- **Unshareable**: using one skill across several Agents means copy-paste — edit one copy, forget the other, versions silently drift apart.

SkillReader is built for exactly these three problems.

## What it does

> **Two core capabilities**: SkillReader does just two things, and does them well — **📖 read** your skill sources, and **🔗 share** them across all your Agents. The two screenshots below are the real UI for exactly these two pillars.

### 📖 Reading

- Detects skill packages (directories with `SKILL.md`, or standalone `.md` files), showing descriptions and md/py file stats
- Tree browsing of package internals: `references/` docs, `scripts/`, `assets/`, with the main document marked
- Rendered Markdown: YAML frontmatter cards, code highlighting, right-side table of contents (scroll-following)
- Script viewing: `.py` and other code files with line numbers and selection-to-copy
- Direct preview of images / PDF / JSON / YAML
- Reading / source mode toggle (`⌘/`)
- In-page find (`Cmd+F`): all matches highlighted, Enter to jump between them
- Global search over skill names / descriptions / content; reveal files in Finder
- `⌘E` opens the current file in your default editor (VSCode, Typora, etc.) — edit, save, done

<p align="center">
  <img src="docs/screenshots/skillreader-main.jpg" alt="SkillReader reading UI: skill package list on the left, rendered SKILL.md in the center (YAML frontmatter card, code highlighting, right-side outline), toolbar on top" width="880">
</p>

### 🔗 Share skills (Agent interop · single source of truth)

- `~/.agent/library` is the single source of truth. When an Agent is enabled, all its real skills are auto-"adopted" into the library and its folders replaced by symlinks to the library — the source Agent itself and every distributed Agent point at the same copy, so one edit updates all
- Library entries are named `<ownerAgentId>__<skillName>` (e.g. `claude-code__ego-browser`) so same-named skills across Agents never collide
- Or right-click a skill → "复制到中心库并分发…" to import manually and pick target Agents; top-bar "Sync" rebuilds distribution anytime
- Before adoption the original folders are moved to `~/.agent/backups/<agentId>/` (recoverable); besides adoption the app only cleans up links it created pointing to the library, and never touches Agents' own skills

The setup view auto-detects 12 common Agents (Claude Code, WorkBuddy, OpenClaw, Codex CLI, Gemini CLI, Trae, QoderWork, Kimi Code…) — it recognizes whatever you have installed.
Agents not on the list can be **added manually**: drag a skill folder into the setup view or click the dashed box to pick one — all skills inside are discovered recursively.

<p align="center">
  <img src="docs/screenshots/skillreader-setup.jpg" alt="Configure skill sources: enable the Agents installed on this machine; SkillReader mounts their skill libraries automatically — the prerequisite for sharing" width="880">
</p>


## Installation

**Option 1 · Download** (recommended): grab `SkillReader-<version>.dmg` from
[Releases](https://github.com/huweidong-ai/skill-reader/releases/latest), open it and drag
SkillReader into Applications (unsigned builds: right-click → Open on first launch).

**Option 2 · Homebrew**:

```bash
brew tap huweidong-ai/tap
brew install --cask skillreader
```

**Option 3 · Build from source**:

```bash
cd SkillReaderApp
./scripts/build_app.sh
open /Applications/SkillReader.app
```

Requirements: macOS 14+, Xcode Command Line Tools (with Swift 6).

## Usage

1. Complete Agent setup on first launch (enable installed Agents), the reader mounts their skill libraries
2. Click a skill name in the sidebar to expand its file tree — `SKILL.md` opens automatically; click any file to view it
3. Top-bar search filters the list as you type; press Enter for full-content search
4. Right-click a skill → "互通：复制到中心库并分发…": import to library, then pick target Agents
5. "Distribute to platforms" saves immediately; the top-bar "Sync" rebuilds distribution
6. "Copy code" copies the whole file; "Reveal" shows it in Finder
7. Press `Esc` to jump back to the skill's main document from a sub-file

## Theme

System-blue theme that follows light/dark mode; code blocks stay dark-highlighted in light mode.

## Data safety

The app writes only symbolic links into the library and each Agent's distribution dir — it never copies or
overwrites any Agent's own skill content. Pure file IO, no process spawning.

## Development

```bash
cd SkillReaderApp
swift build                          # compile
.build/debug/SkillReader --self-test # data-layer self-test (79 assertions)
.build/debug/SkillReader --render-smoke  # render-pipeline self-test
```

## License

MIT
