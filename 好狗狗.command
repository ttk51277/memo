#!/bin/bash
# 好狗狗 · macOS 备用版（纯系统自带 osascript，不依赖 .app / 不需要编译）
# 双击运行，或在终端里： bash 好狗狗.command
# 会弹出系统对话框，写着「好狗狗」，标题「新留言」

osascript <<'APPLESCRIPT'
set msg to "好狗狗"
set senderName to "姐姐"
set dialogText to msg & return & return & "FROM: " & senderName

set theDialog to display dialog dialogText buttons {"知道了"} default button 1 with title "新留言" giving up after 60
APPLESCRIPT
