#!/bin/bash
# 好狗狗 · macOS 一键版
# 同时做两件事：
#   1) 尝试启动原生 App（带打字机效果）—— 若被 Gatekeeper 拦，系统会静默拒绝，不打扰用户
#   2) 立刻弹出系统对话框版（osascript 是系统自带程序，永远不会被拦）
# 所以无论哪种情况，用户都一定能看到「好狗狗」。
cd "$(dirname "$0")" || exit 1

if [ -d "好狗狗.app" ]; then
  open "好狗狗.app" >/dev/null 2>&1 &
fi

exec bash "好狗狗.command"
