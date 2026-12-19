#!/bin/bash
# 好狗狗 · macOS 备用版（纯系统自带 osascript，不依赖 .app）
# 双击或在终端运行：bash 好狗狗.command

osascript -e 'display dialog "好狗狗" buttons {"好"} default button 1 with title "新留言" giving up after 120'
