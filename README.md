# jeniuscodexcomputeruse

Agent Skill for **Google Antigravity / Claude Code / Gemini CLI** that delegates visual macOS desktop & browser UI automation to **OpenAI Codex CLI** (`codex` with native `computer_use` / `SkyComputerUseClient`), monitors execution via Codex session rollout JSONL logs without shell polling, and verifies visual outcomes with `peekaboo`.

## Features

- **One-Command Isolated Launch (`scripts/launch_codex_cu.sh`)**: Boots Codex CLI in a fresh `Terminal.app` window (0% context overhead, <1s startup with unrelated MCP servers disabled) and mounts `SkyComputerUseClient` as `native_computer`.
- **Chrome Protected-URL Pre-Flight (`--url`)**: Automatically opens a clean foreground Chrome tab on the target website before launching Codex, preventing session aborts when a previous tab was on a restricted URL.
- **Zero-Token Live Telemetry (`scripts/inspect_latest_rollout.py`)**: Parses `~/.codex/sessions/YYYY/MM/DD/rollout-*.jsonl` to report `running` / `completed` status, elapsed seconds, left/right click & drag counts, and final answers.
- **Batch App Pre-Authorization (`scripts/batch_authorize.py`)**: Generates a single-`exec` sequential authorization queue so users can manually grant `2. Always allow` across dozens of macOS apps in one sitting.
- **62-App Tested Reference (`references/authorized_apps.md`)**: Battle-tested macOS bundle IDs, `.app` cold-boot path overrides, windowless app pre-open rules (`Preview`, `QuickTime Player`), and iOS-wrapper fallback routing (`peekaboo`).

## Installation

### Option 1: Clone directly into Antigravity Global Skills

```bash
git clone https://github.com/wxshunbang-ui/jeniuscodexcomputeruse.git \
  ~/.gemini/config/skills/jeniuscodexcomputeruse
```

### Option 2: Install from Release `.zip`

```bash
unzip jeniuscodexcomputeruse.zip -d ~/.gemini/config/skills/
```

## Quick Usage

```bash
# Desktop app automation (background Terminal when app is already pre-authorized)
~/.gemini/config/skills/jeniuscodexcomputeruse/scripts/launch_codex_cu.sh \
  --no-activate \
  --prompt "请使用 native_computer 操作 macOS 的「文本编辑」(com.apple.TextEdit)..."

# Chrome web automation (pre-opens target URL in a clean foreground tab)
~/.gemini/config/skills/jeniuscodexcomputeruse/scripts/launch_codex_cu.sh \
  --url "https://www.nio.cn" \
  --no-activate \
  --prompt-file /path/to/prompt.txt

# Inspect live status & click telemetry
python3 ~/.gemini/config/skills/jeniuscodexcomputeruse/scripts/inspect_latest_rollout.py
```

## Directory Structure

```text
jeniuscodexcomputeruse/
├── SKILL.md                          # Agent skill instructions & workflow runbook
├── README.md                         # Installation & quick-start documentation
├── references/
│   └── authorized_apps.md            # Tested macOS app identifiers & compatibility notes
└── scripts/
    ├── launch_codex_cu.sh            # Isolated Terminal launcher for Codex Computer Use
    ├── inspect_latest_rollout.py     # Rollout JSONL status & telemetry parser
    └── batch_authorize.py            # Sequential interactive batch authorization helper
```
