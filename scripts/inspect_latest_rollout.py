#!/usr/bin/env python3
"""Inspect the latest Codex CLI Computer Use rollout log for live status and telemetry."""

import glob
import json
import os
import sys
from collections import Counter


def find_latest_rollout(explicit_path=None):
    if explicit_path:
        return explicit_path
    pattern = os.path.expanduser("~/.codex/sessions/*/*/*/rollout-*.jsonl")
    files = glob.glob(pattern)
    if not files:
        return None
    return max(files, key=os.path.getmtime)


def main():
    explicit = sys.argv[1] if len(sys.argv) > 1 else None
    path = find_latest_rollout(explicit)
    if not path or not os.path.exists(path):
        print(json.dumps({"ok": False, "error": "No Codex rollout session found."}, ensure_ascii=False))
        sys.exit(1)

    tool_counts = Counter()
    click_buttons = Counter()
    status = "running"
    last_agent_message = None
    last_commentary = None
    duration_ms = None
    last_tool_error = None
    total_lines = 0

    with open(path, "r", encoding="utf-8") as f:
        for line in f:
            total_lines += 1
            line = line.strip()
            if not line:
                continue
            try:
                obj = json.loads(line)
            except json.JSONDecodeError:
                continue

            payload = obj.get("payload", {})
            ptype = payload.get("type")

            if ptype == "task_complete":
                status = "completed"
                last_agent_message = payload.get("last_agent_message")
                duration_ms = payload.get("duration_ms")
            elif ptype == "item_completed":
                item = payload.get("item", {})
                itype = item.get("type")
                if itype == "McpToolCall":
                    tool = item.get("tool", "unknown")
                    tool_counts[tool] += 1
                    if tool == "click":
                        btn = item.get("arguments", {}).get("mouse_button", "left")
                        click_buttons[btn] += 1
                    if item.get("status") == "failed":
                        content = item.get("result", {}).get("content", [])
                        if content and isinstance(content[0], dict):
                            last_tool_error = content[0].get("text", "")[:300]
                elif itype == "AgentMessage":
                    phase = item.get("phase")
                    texts = [c.get("text", "") for c in item.get("content", []) if isinstance(c, dict)]
                    joined = "\n".join(t for t in texts if t)
                    if phase == "commentary" and joined:
                        last_commentary = joined
                    elif phase == "final_answer" and joined:
                        last_agent_message = joined

    result = {
        "ok": True,
        "rollout_path": path,
        "total_lines": total_lines,
        "status": status,
        "duration_sec": round(duration_ms / 1000.0, 2) if isinstance(duration_ms, (int, float)) else None,
        "tool_counts": dict(tool_counts),
        "click_buttons": dict(click_buttons),
        "last_tool_error": last_tool_error,
        "last_commentary": last_commentary,
        "last_agent_message": last_agent_message,
    }
    print(json.dumps(result, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
