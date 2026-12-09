#!/bin/zsh
set -euo pipefail

# Cleanly terminate and close completed jeniuscodexcomputeruse Terminal windows.
# Usage:
#   close_codex_cu.sh --window-id <WID>
#   close_codex_cu.sh --all

MODE="all"
TARGET_WID=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --window-id)
      MODE="single"
      TARGET_WID="$2"
      shift 2
      ;;
    --all)
      MODE="all"
      shift
      ;;
    -h|--help)
      echo "Usage: close_codex_cu.sh [--window-id <WID> | --all]"
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      exit 1
      ;;
  esac
done

python3 - "$MODE" "$TARGET_WID" <<'PY'
import subprocess, sys, time

mode, target_wid = sys.argv[1], sys.argv[2]

def close_wid(wid: int):
    try:
        tty = subprocess.check_output(
            ["osascript", "-e", f'tell application "Terminal" to get tty of selected tab of window id {wid}'],
            stderr=subprocess.DEVNULL, text=True
        ).strip()
    except subprocess.CalledProcessError:
        return False
    short_tty = tty.replace("/dev/", "")
    try:
        out = subprocess.check_output(["ps", "-t", short_tty, "-o", "pid=,comm="], stderr=subprocess.DEVNULL, text=True)
        for ln in out.splitlines():
            parts = ln.strip().split(None, 1)
            if len(parts) == 2 and ("codex" in parts[1] or "SkyComputerUse" in parts[1]):
                subprocess.run(["kill", "-TERM", parts[0]], stderr=subprocess.DEVNULL, check=False)
        time.sleep(0.35)
    except subprocess.CalledProcessError:
        pass
    subprocess.run(
        ["osascript", "-e", f'tell application "Terminal" to close window id {wid} saving no'],
        stderr=subprocess.DEVNULL, check=False
    )
    print(f"CLOSED_WINDOW: {wid}")
    return True

if mode == "single" and target_wid:
    close_wid(int(target_wid))
    sys.exit(0)

# Close all Terminal windows running SkyComputerUseClient / native_computer codex
try:
    raw = subprocess.check_output(["osascript", "-e", '''tell application "Terminal"
  set out to ""
  repeat with w in windows
    set wid to id of w
    set procs to (processes of selected tab of w) as text
    set tname to name of w
    set out to out & wid & "|||" & procs & "|||" & tname & linefeed
  end repeat
  return out
end tell'''], stderr=subprocess.DEVNULL, text=True)
except subprocess.CalledProcessError:
    sys.exit(0)

closed = 0
for ln in raw.splitlines():
    if "|||" not in ln:
        continue
    wid_s, procs, tname = ln.split("|||", 2)
    if "SkyComputerUse" in procs or "mcp_servers.native_computer" in tname or "jeniuscodexcomputeruse" in tname:
        if close_wid(int(wid_s)):
            closed += 1
print(f"TOTAL_CLOSED: {closed}")
PY
