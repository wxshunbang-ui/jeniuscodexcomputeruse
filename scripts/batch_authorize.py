#!/usr/bin/env python3
"""Generate and launch a single-exec sequential authorization queue in Terminal
so the user can manually select '2. Always allow' back-to-back for new macOS apps."""

import os
import plistlib
import subprocess
import sys
import tempfile


def resolve_app_target(app_path: str):
    app_path = os.path.abspath(app_path)
    info = os.path.join(app_path, "Contents", "Info.plist")
    name = os.path.basename(app_path).removesuffix(".app")
    if os.path.exists(info):
        try:
            with open(info, "rb") as f:
                pl = plistlib.load(f)
            name = pl.get("CFBundleDisplayName") or pl.get("CFBundleName") or name
        except Exception:
            pass
    return name, app_path


def main():
    if len(sys.argv) < 2 or sys.argv[1] in ("-h", "--help"):
        print("Usage: batch_authorize.py '/Applications/NewApp1.app' '/Applications/NewApp2.app' ...")
        sys.exit(0)

    items = [resolve_app_target(p) for p in sys.argv[1:]]
    lines = "\n".join(
        f'{idx}. ["{name}", "{target}"]'
        for idx, (name, target) in enumerate(items, 1)
    )
    prompt = (
        f"请使用 native_computer 为用户集中触发以下 {len(items)} 个新 macOS 应用的访问授权"
        "（需要访问应用时请显示授权提示，由用户本人在终端逐个手动选择 2. Always allow）：\n\n"
        "直接在一次 exec 脚本中用 for 循环逐一调用 `tools.mcp__native_computer__get_app_state({ app: target })`，"
        "每项用 try/catch 包裹以免单项报错中断循环；不要调用 image(...)、不要打印无障碍长文本。"
        "若返回运行中的 cell_id，请持续调用 wait（yield_time_ms: 30000）直到全部循环结束，最后输出授权成功与报错表格：\n\n"
        f"{lines}\n"
    )

    fd, prompt_file = tempfile.mkstemp(prefix="codex_batch_auth_", suffix=".txt")
    with os.fdopen(fd, "w", encoding="utf-8") as f:
        f.write(prompt)

    launcher = os.path.join(os.path.dirname(__file__), "launch_codex_cu.sh")
    subprocess.run([launcher, "--prompt-file", prompt_file], check=True)


if __name__ == "__main__":
    main()
