#!/usr/bin/env python3
"""
Detached auto-close watcher for jeniuscodexcomputeruse Terminal windows.
Watches the Codex rollout JSONL spawned by launch_codex_cu.sh; once the rollout
records `task_complete` (or the codex process on that window's tty exits),
cleanly terminates idle codex/SkyComputerUseClient processes on ONLY that exact
window's tty and closes ONLY that exact Terminal window without confirmation popups.
"""
from __future__ import annotations

import argparse
import glob
import json
import os
import subprocess
import sys
import time


def get_window_tty(wid: int) -> str | None:
    try:
        out = subprocess.check_output(
            ["osascript", "-e", f'tell application "Terminal" to get tty of selected tab of window id {wid}'],
            stderr=subprocess.DEVNULL,
            text=True,
        ).strip()
        return out or None
    except subprocess.CalledProcessError:
        return None


def tty_has_codex(short_tty: str) -> bool:
    try:
        out = subprocess.check_output(
            ["ps", "-t", short_tty, "-o", "pid=,comm="],
            stderr=subprocess.DEVNULL,
            text=True,
        )
        return any("codex" in ln or "SkyComputerUse" in ln for ln in out.splitlines())
    except subprocess.CalledProcessError:
        return False


def find_session_rollout(launch_ts: float) -> str | None:
    pattern = os.path.expanduser("~/.codex/sessions/*/*/*/rollout-*.jsonl")
    cands = []
    for p in glob.glob(pattern):
        try:
            st = os.stat(p)
            # Match files created/modified at or after launch_ts - 1.5s
            if st.st_mtime >= launch_ts - 1.5:
                cands.append((st.st_birthtime if hasattr(st, "st_birthtime") else st.st_mtime, p))
        except OSError:
            continue
    if not cands:
        return None
    # Pick the earliest newly created rollout after launch_ts (belongs to this launch)
    after = [c for c in cands if c[0] >= launch_ts - 2.0]
    if after:
        after.sort(key=lambda x: x[0])
        return after[0][1]
    cands.sort(key=lambda x: x[0], reverse=True)
    return cands[0][1]


def rollout_is_completed(path: str) -> bool:
    try:
        with open(path, "r", encoding="utf-8") as f:
            for line in f:
                if '"task_complete"' not in line:
                    continue
                try:
                    obj = json.loads(line)
                    if obj.get("payload", {}).get("type") == "task_complete":
                        return True
                except json.JSONDecodeError:
                    continue
    except OSError:
        return False
    return False


def close_window_cleanly(wid: int) -> None:
    tty = get_window_tty(wid)
    if tty:
        short_tty = tty.replace("/dev/", "")
        try:
            out = subprocess.check_output(
                ["ps", "-t", short_tty, "-o", "pid=,comm="],
                stderr=subprocess.DEVNULL,
                text=True,
            )
            pids = []
            for ln in out.splitlines():
                parts = ln.strip().split(None, 1)
                if len(parts) == 2 and ("codex" in parts[1] or "SkyComputerUse" in parts[1]):
                    pids.append(parts[0])
            for pid in pids:
                subprocess.run(["kill", "-TERM", pid], stderr=subprocess.DEVNULL, check=False)
            if pids:
                time.sleep(0.5)
        except subprocess.CalledProcessError:
            pass
    subprocess.run(
        ["osascript", "-e", f'tell application "Terminal" to close window id {wid} saving no'],
        stderr=subprocess.DEVNULL,
        check=False,
    )


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--window-id", type=int, required=True)
    ap.add_argument("--launch-ts", type=float, required=True)
    ap.add_argument("--grace", type=float, default=3.0)
    ap.add_argument("--timeout", type=float, default=3600.0)
    args = ap.parse_args()

    deadline = time.time() + args.timeout
    rollout_path: str | None = None
    saw_codex = False

    # Wait briefly for Terminal tab & Codex CLI to initialize
    time.sleep(3.0)

    while time.time() < deadline:
        tty = get_window_tty(args.window_id)
        if not tty:
            # Window already closed by user or another script
            return
        short_tty = tty.replace("/dev/", "")
        running = tty_has_codex(short_tty)
        if running:
            saw_codex = True
        elif saw_codex:
            # Codex process already exited on its own
            time.sleep(1.0)
            close_window_cleanly(args.window_id)
            return

        if not rollout_path:
            rollout_path = find_session_rollout(args.launch_ts)
        if rollout_path and rollout_is_completed(rollout_path):
            time.sleep(args.grace)
            close_window_cleanly(args.window_id)
            return

        time.sleep(2.0)


if __name__ == "__main__":
    main()
