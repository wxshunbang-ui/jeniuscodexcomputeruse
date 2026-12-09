# jeniuscodexcomputeruse (v1.2.0 · Auto-Close Terminal Edition)

Agent Skill for **Google Antigravity / Claude Code / Claude Desktop / Gemini CLI / OpenAI Codex / Cursor** that delegates visual macOS desktop & browser UI automation to **OpenAI Codex CLI** (`codex` with native `computer_use` / `SkyComputerUseClient`), monitors execution via Codex session rollout JSONL logs without shell polling, **automatically closes completed Terminal windows with zero leftovers**, and verifies visual outcomes with `Cua Driver` (`cua-driver`).

## What's New in v1.2.0

- **Auto-Close Completed Terminal (`scripts/auto_close_watcher.py`)**: Enabled by default in `launch_codex_cu.sh` (pass `--keep-open` only when debugging). Monitors the exact Codex rollout JSONL spawned by that run; 3 seconds after `task_complete` is written, cleanly terminates idle `codex` / `SkyComputerUseClient` processes on **only that exact window's tty** and closes **only that exact Terminal window ID** without triggering macOS process-termination popups — while preserving all rollout logs permanently in `~/.codex/sessions/`.
- **Manual Cleanup Helper (`scripts/close_codex_cu.sh`)**: Run `close_codex_cu.sh --window-id <WID>` or `close_codex_cu.sh --all` to sweep any lingering Codex Computer Use Terminal windows without touching unrelated user shells.
- **One-Click Multi-Agent Installer (`scripts/install.sh`)**: Syncs the skill across Antigravity, Gemini CLI, Claude Code / Claude Desktop, Codex CLI, `~/.agents/skills`, and Cursor in one command.
- **Restricted URL Auto-Routing**: Explicitly documents `channels.weixin.qq.com` (WeChat Channels) as restricted by `SkyComputerUseClient` so agents immediately fall back to `Cua Driver` (`cua-driver`).

## Core Features

- **One-Command Isolated Launch (`scripts/launch_codex_cu.sh`)**: Boots Codex CLI in a fresh `Terminal.app` window (<1s startup with unrelated MCP servers disabled) and mounts `SkyComputerUseClient` as `native_computer`.
- **Chrome Protected-URL Pre-Flight (`--url`)**: Automatically opens a clean foreground Chrome tab on the target website before launching Codex.
- **Zero-Token Live Telemetry (`scripts/inspect_latest_rollout.py`)**: Parses `~/.codex/sessions/YYYY/MM/DD/rollout-*.jsonl` to report `running` / `completed` status, elapsed seconds, click/drag counts, and final answers.
- **Batch App Pre-Authorization (`scripts/batch_authorize.py`)**: Sequential authorization helper for granting `2. Always allow` across dozens of macOS apps in one sitting.
- **62-App Tested Reference (`references/authorized_apps.md`)**: Battle-tested macOS bundle IDs, `.app` cold-boot path overrides, windowless app pre-open rules (`Preview`, `QuickTime Player`), and iOS-wrapper fallback routing (`cua-driver`).

## Installation

### Option 1: Install from Release `.zip` (Recommended)

```bash
unzip jeniuscodexcomputeruse-v1.2-universal.zip
bash ./jeniuscodexcomputeruse/scripts/install.sh
```

- **Claude Desktop GUI**: Upload `jeniuscodexcomputeruse-v1.2-claude-desktop.zip` directly in `Claude Desktop -> Settings -> Capabilities -> Skills -> Upload skill`.

### Option 2: Clone directly into Antigravity Global Skills

```bash
git clone https://github.com/wxshunbang-ui/jeniuscodexcomputeruse.git \
  ~/.gemini/config/skills/jeniuscodexcomputeruse
bash ~/.gemini/config/skills/jeniuscodexcomputeruse/scripts/install.sh
```

## Quick Usage

```bash
# Desktop app automation (background Terminal + auto-closes on completion)
~/.gemini/config/skills/jeniuscodexcomputeruse/scripts/launch_codex_cu.sh \
  --no-activate \
  --prompt "请使用 native_computer 操作 macOS 的「文本编辑」(com.apple.TextEdit)..."

# Chrome web automation (pre-opens target URL + auto-closes on completion)
~/.gemini/config/skills/jeniuscodexcomputeruse/scripts/launch_codex_cu.sh \
  --url "https://www.nio.cn" \
  --no-activate \
  --prompt-file /path/to/prompt.txt

# Inspect live status & click telemetry
python3 ~/.gemini/config/skills/jeniuscodexcomputeruse/scripts/inspect_latest_rollout.py

# Belt-and-suspenders cleanup of any lingering Codex CU Terminal windows
~/.gemini/config/skills/jeniuscodexcomputeruse/scripts/close_codex_cu.sh --all
```

## Directory Structure

```text
jeniuscodexcomputeruse/
├── SKILL.md                          # v1.2.0 Agent skill instructions & workflow runbook
├── README.md                         # Installation & quick-start documentation
├── references/
│   └── authorized_apps.md            # Tested macOS app identifiers & compatibility notes
└── scripts/
    ├── launch_codex_cu.sh            # Isolated Terminal launcher (auto-close enabled by default)
    ├── auto_close_watcher.py         # Detached rollout watcher that cleanly closes finished Terminal windows
    ├── close_codex_cu.sh             # Manual / belt-and-suspenders Terminal window cleanup helper
    ├── inspect_latest_rollout.py     # Rollout JSONL status & telemetry parser
    ├── batch_authorize.py            # Sequential interactive batch authorization helper
    └── install.sh                    # macOS one-click multi-agent installer
```
