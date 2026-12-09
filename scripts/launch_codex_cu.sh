#!/bin/zsh
set -euo pipefail

# Launch OpenAI Codex CLI with native macOS Computer Use (SkyComputerUseClient)
# inside a new Terminal.app window.

if [[ -z "${CODEX_BIN:-}" ]]; then
  CODEX_BIN="$(command -v codex || true)"
  if [[ -z "$CODEX_BIN" && -d "$HOME/.nvm/versions/node" ]]; then
    CODEX_BIN="$(ls -1d "$HOME"/.nvm/versions/node/*/bin/codex 2>/dev/null | tail -n 1 || true)"
  fi
  if [[ -z "$CODEX_BIN" && -x "/opt/homebrew/bin/codex" ]]; then
    CODEX_BIN="/opt/homebrew/bin/codex"
  fi
fi

if [[ -z "$CODEX_BIN" || ! -x "$CODEX_BIN" ]]; then
  echo "Error: codex CLI binary not found." >&2
  exit 1
fi

SKY_BIN="${SKY_BIN:-$HOME/.codex/computer-use/Codex Computer Use.app/Contents/SharedSupport/SkyComputerUseClient.app/Contents/MacOS/SkyComputerUseClient}"
if [[ ! -x "$SKY_BIN" ]]; then
  echo "Error: SkyComputerUseClient not found at: $SKY_BIN" >&2
  exit 1
fi

PROMPT=""
PROMPT_FILE=""
TARGET_URL=""
WORKDIR="/private/tmp"
ACTIVATE_TERMINAL="1"
AUTO_CLOSE="1"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --prompt)
      PROMPT="$2"
      shift 2
      ;;
    --prompt-file)
      PROMPT_FILE="$2"
      shift 2
      ;;
    --url)
      TARGET_URL="$2"
      shift 2
      ;;
    --cwd)
      WORKDIR="$2"
      shift 2
      ;;
    --no-activate)
      ACTIVATE_TERMINAL="0"
      shift
      ;;
    --keep-open)
      AUTO_CLOSE="0"
      shift
      ;;
    -h|--help)
      cat <<'EOF'
Usage: launch_codex_cu.sh (--prompt "<text>" | --prompt-file <file>) [--url "<https://...>"] [--cwd <dir>] [--no-activate] [--keep-open]
EOF
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      exit 1
      ;;
  esac
done

if [[ -n "$PROMPT_FILE" ]]; then
  if [[ ! -f "$PROMPT_FILE" ]]; then
    echo "Error: prompt file not found: $PROMPT_FILE" >&2
    exit 1
  fi
  PROMPT="$(cat "$PROMPT_FILE")"
fi

if [[ -z "$PROMPT" ]]; then
  echo "Error: either --prompt or --prompt-file is required." >&2
  exit 1
fi

# Pre-open a clean Chrome foreground tab if --url is specified
if [[ -n "$TARGET_URL" ]]; then
  open -a "Google Chrome" "$TARGET_URL"
  sleep 1
fi

RUNNER_DIR="${TMPDIR:-/tmp}/jeniuscodexcomputeruse"
mkdir -p "$RUNNER_DIR"
STAMP="$(date +%Y%m%d_%H%M%S)_$$"
PROMPT_TMP="$RUNNER_DIR/prompt_${STAMP}.txt"
RUNNER_SH="$RUNNER_DIR/run_${STAMP}.sh"
CODEX_DIR="$(dirname "$CODEX_BIN")"

printf '%s' "$PROMPT" > "$PROMPT_TMP"

cat > "$RUNNER_SH" <<EOF
#!/bin/zsh
cd "$WORKDIR"
export PATH="$CODEX_DIR:/opt/homebrew/bin:/usr/local/bin:\$PATH"
PROMPT_CONTENT="\$(cat "$PROMPT_TMP")"
exec "$CODEX_BIN" \\
  -c mcp_servers.node_repl.enabled=false \\
  -c mcp_servers.computer-use.enabled=false \\
  -c mcp_servers.k60-adb.enabled=false \\
  -c mcp_servers.gflow.enabled=false \\
  -c mcp_servers.omni-workbench.enabled=false \\
  --sandbox read-only \\
  -a on-request \\
  --disable plugins \\
  --disable hooks \\
  --disable apps \\
  --disable shell_tool \\
  --enable computer_use \\
  -c 'forced_login_method="chatgpt"' \\
  -c 'mcp_servers.native_computer.command="$SKY_BIN"' \\
  -c 'mcp_servers.native_computer.args=["mcp"]' \\
  -c mcp_servers.native_computer.enabled=true \\
  "\$PROMPT_CONTENT"
EOF

chmod +x "$RUNNER_SH"

LAUNCH_TS="$(python3 -c 'import time; print(f"{time.time():.3f}")')"

if [[ "$ACTIVATE_TERMINAL" == "1" ]]; then
  TERM_REF="$(osascript -e "tell application \"Terminal\"
    activate
    do script \"$RUNNER_SH\"
  end tell")"
else
  TERM_REF="$(osascript -e "tell application \"Terminal\"
    do script \"$RUNNER_SH\"
  end tell")"
fi

WINDOW_ID="$(printf '%s' "$TERM_REF" | sed -n 's/.*window id \([0-9][0-9]*\).*/\1/p')"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

if [[ "$AUTO_CLOSE" == "1" && -n "$WINDOW_ID" && -x "$SCRIPT_DIR/auto_close_watcher.py" ]]; then
  nohup python3 "$SCRIPT_DIR/auto_close_watcher.py" \
    --window-id "$WINDOW_ID" \
    --launch-ts "$LAUNCH_TS" \
    --grace 3 \
    >/dev/null 2>&1 </dev/null &
fi

echo "LAUNCHED: $TERM_REF"
echo "WINDOW_ID: ${WINDOW_ID:-unknown}"
echo "AUTO_CLOSE: $AUTO_CLOSE"
echo "RUNNER: $RUNNER_SH"
