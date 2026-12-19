#!/bin/bash
# 好狗狗 · macOS 备用版（纯系统自带 osascript，不依赖 .app）
# 双击或在终端运行：bash 好狗狗.command

osascript <<'OSA'
tell application "System Events"
  set frontApp to name of first application process whose frontmost is true
end tell

display dialog "好狗狗" buttons {"好"} default button 1 with title "新留言" giving up after 120
OSA
