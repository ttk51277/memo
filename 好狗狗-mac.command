#!/bin/bash
# 好狗狗 · macOS 一键版
# 优先运行原生 App（带打字机效果）；若 App 无法启动，自动退回系统对话框版。
cd "$(dirname "$0")" || exit 1

APP="好狗狗.app"

if [ -d "$APP" ]; then
  open "$APP" 2>/dev/null
  sleep 2
  if pgrep -x haogougou >/dev/null 2>&1; then
    exit 0
  fi
fi

echo "原生 App 未能启动，改用系统对话框版…"
bash "好狗狗.command"
