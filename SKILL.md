---
name: jeniuscodexcomputeruse
version: "1.2.0"
description: >-
  Launch OpenAI Codex CLI with native macOS Computer Use (native_computer / SkyComputerUseClient)
  in a fresh Terminal window to visually control any local macOS app or Google Chrome/Safari webpage
  (62+ pre-authorized Mac apps including Chrome, Safari, Finder, Freeform, TextEdit, Notes, WeChat,
  QQ, Telegram, Baidu Netdisk, CapCut, Douyin, Word/Excel/PPT/WPS/iWork, etc.), automatically close
  completed Terminal windows via auto_close_watcher.py, and verify results via Codex rollout logs
  and Cua Driver screenshots. Use whenever the user asks to invoke Codex CLI's computer_use capability
  to operate a macOS application or browser task.
---

# Codex CLI Computer Use (`jeniuscodexcomputeruse`)

Delegate visual macOS desktop and browser UI tasks to **OpenAI Codex CLI** (`codex` with `--enable computer_use` and `SkyComputerUseClient` mounted as `native_computer`), monitor execution via Codex's session rollout JSONL without shell polling, and visually verify the finished result via `cua-driver` (`Cua Driver` MCP / CLI).

## Prerequisites & Pre-Authorized App Catalog

- **Codex CLI**: `$HOME/.nvm/versions/node/v22.22.0/bin/codex` (or `command -v codex`).
- **Codex Computer Use Client**: `$HOME/.codex/computer-use/Codex Computer Use.app/Contents/SharedSupport/SkyComputerUseClient.app/Contents/MacOS/SkyComputerUseClient`.
- **Verification & Restricted-Domain Tool**: `/Users/jiangshun/.local/bin/cua-driver` (`cua-driver` MCP / CLI, Screen Recording + Accessibility granted).
- **Pre-Authorized Apps (Zero Prompt)**: **62+ common macOS apps** on this machine already have permanent `2. Always allow` consent saved in `SkyComputerUseClient`. Check [authorized_apps.md](./references/authorized_apps.md) for exact tested target identifiers (`bundleId` vs `/Applications/<App>.app` path) and known unsupported iPadOS wrapper apps.

## Critical Pre-Flight Rules (Real-World Pitfalls)

1. **Chrome / Safari Protected-URL Pre-Flight**:
   - If Chrome's current foreground tab is on a restricted URL (e.g. Gmail, Google Account, ChatGPT, banking, or `channels.weixin.qq.com` WeChat Channels), `SkyComputerUseClient` immediately aborts the session (`Computer Use is not allowed on the current browser URL`).
   - **Always pass `--url "<target_url>"`** to [launch_codex_cu.sh](./scripts/launch_codex_cu.sh) for web tasks so macOS opens a clean foreground tab directly on the target website without touching existing tabs. For permanently restricted sites such as `channels.weixin.qq.com`, switch directly to `cua-driver` (`Cua Driver` MCP / `/Users/jiangshun/.local/bin/cua-driver`) instead of retrying `SkyComputerUseClient`.
2. **Windowless Document Apps (`Preview`, `QuickTime Player`, `OneDrive`)**:
   - Launching `Preview.app` or `QuickTime Player.app` empty creates zero `AXWindow`s, causing `SkyComputerUseClient` to fail with `server error -10005: timeoutReached`.
   - Always open a concrete file/folder first (`open -a Preview "/path/to/file.png"`) before invoking Codex on windowless apps.
3. **Heavy Cold-Start Apps (`Word`, `Excel`, `Infuse`, `Immersive Translate`)**:
   - Pass the full `.app` bundle path (e.g. `"/Applications/Microsoft Word.app"`, `"/Applications/Microsoft Excel.app"`, `"/Applications/Infuse.app"`) rather than bundle ID in Codex's `native_computer` calls so cold-launch resolution succeeds reliably.
4. **iPadOS / iOS Wrapper Apps on Apple Silicon (Unsupported by `SkyComputerUseClient`)**:
   - `小红书` (`rednote.app`), `哔哩哔哩HD` (`哔哩哔哩HD.app`), `115网盘` (`115.app`), and `网易爆米花` (`网易爆米花.app`) are iOS Wrapper apps; `SkyComputerUseClient` returns `Running application not found`.
   - For iOS Wrapper apps on macOS, tell the user and use `cua-driver` (`Cua Driver` MCP / CLI) directly instead of `SkyComputerUseClient`.
5. **macOS Freeform (`无边记`) Capability Note**:
   - macOS desktop `Freeform.app` (`com.apple.freeform`) only exposes Sticky Notes, Text Boxes, Shapes, Tables, Media, and Connectors (no iPadOS freehand Apple Pencil brush tool). If a task strictly requires freehand brush strokes, use a web canvas in Chrome (e.g. `excalidraw.com` or `jspaint.app`) or compose with Freeform Shapes/Text layers.

## Standard Execution Workflow

### Step 1: Check Target Identifier & Choose Foreground Mode

- Look up the target app in [authorized_apps.md](./references/authorized_apps.md).
- **If already pre-authorized**: pass **`--no-activate`** to [launch_codex_cu.sh](./scripts/launch_codex_cu.sh) so `Terminal.app` stays quietly in the background without stealing window focus from the target app, and runs 100% zero-touch.
- **If targeting a newly installed app not yet authorized**: omit `--no-activate` so `Terminal.app` comes to the front, and ask the user to select **`2. Always allow`** once in Terminal. (To batch-authorize multiple newly installed apps in one sitting, use [batch_authorize.py](./scripts/batch_authorize.py).)

### Step 2: Craft a High-Precision Task Prompt for Codex

Include these concrete guidelines in the prompt passed to Codex:

1. **Specify exact `app` identifier**: Give both human name and tested `bundleId` / `.app` path (e.g. `「百度网盘」(com.baidu.netdisk)`).
2. **Visual + Coordinate fallback**: Remind Codex to inspect the screenshot returned by `get_app_state` and use pixel coordinates (`click` with `x, y`, `click_count: 2` for double-click, `mouse_button: "right"` for context menus, `drag` for strokes/dragging) whenever the Accessibility tree is sparse.
3. **Chinese text input**: Instruct Codex to prefer `set_value` (or clipboard copy/paste via an authorized text buffer) whenever `type_text` does not commit CJK characters directly.
4. **Batch deterministic actions**: Batch multiple deduced clicks/keystrokes in a single code-mode `exec` turn before calling `get_app_state` again.
5. **Exact duration measurement (when requested)**: Use `store("t0", Date.now())` right before stroke/action #1 and `((Date.now() - load("t0")) / 1000).toFixed(1)` immediately after the final action.
6. **Hard safety boundaries**:
   - Never click final payment/deposit buttons (`支付定金` / `下单付款`).
   - Never attempt to solve or bypass CAPTCHAs, anti-bot challenges, or login walls — stop and report immediately.
   - Report honestly if a requested UI option does not exist rather than fabricating selections.

### Step 3: Launch Codex CLI via Helper Script

```bash
# Pre-authorized desktop app (runs cleanly without stealing focus into Terminal)
$HOME/.gemini/config/skills/jeniuscodexcomputeruse/scripts/launch_codex_cu.sh \
  --no-activate \
  --prompt-file /path/to/prompt.txt

# Pre-authorized Chrome task (pre-opens clean foreground tab on target URL)
$HOME/.gemini/config/skills/jeniuscodexcomputeruse/scripts/launch_codex_cu.sh \
  --url "https://www.nio.cn" \
  --no-activate \
  --prompt-file /path/to/prompt.txt
```

> **Authorization Gate Iron Rule**:
> `launch_codex_cu.sh` uses `-a on-request` (never `-a never`, which causes Codex CLI to auto-decline MCP elicitations for unapproved apps). Never simulate keystrokes/clicks (`cua-driver`, `osascript`) or wrappers to auto-confirm `Allow ChatGPT to use <App>?` permission prompts, and never modify `Codex Computer Use` permission storage.

### Step 4: Monitor Progress Without Shell Polling

- Wait between checks using the `schedule` tool (one-shot timer, `20–45` seconds; **never** use shell `sleep`).
- Inspect live progress, click/screenshot telemetry, errors, and final output via [inspect_latest_rollout.py](./scripts/inspect_latest_rollout.py):

```bash
python3 $HOME/.gemini/config/skills/jeniuscodexcomputeruse/scripts/inspect_latest_rollout.py
```

### Step 5: Visually Verify, Auto-Close Completed Terminal & Present Results

- **`launch_codex_cu.sh` auto-closes its Terminal window by default** (via detached `auto_close_watcher.py` 3 seconds after `task_complete` is recorded in the rollout JSONL; pass `--keep-open` only when debugging). All rollout logs remain permanently saved in `~/.codex/sessions/`.
- Once `inspect_latest_rollout.py` reports `"status": "completed"`:
  1. As a belt-and-suspenders check, ensure the finished Terminal window is closed (`$HOME/.gemini/config/skills/jeniuscodexcomputeruse/scripts/close_codex_cu.sh --window-id <WINDOW_ID>` or `--all`), never leaving idle `codex` Terminal windows behind.
  2. Find the target window via `cua-driver` (`list_windows` MCP tool or `cua-driver call list_windows`).
  3. Capture a verification screenshot via `cua-driver` (`get_window_state` / `get_desktop_state` MCP tool or `screencapture`) and inspect it with `read_file`.
  4. Activate the target app (`osascript -e 'tell application "<AppName>" to activate'`) so the user sees the result right on screen, and report verified metrics and clickable `file://` links.
