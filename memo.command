#!/bin/bash
# 新留言 · macOS 备用版（纯系统自带 osascript，不依赖 .app / 不需要编译）
# 双击运行，或在终端里： bash memo.command
# 会弹出系统对话框：好狗狗 / FROM: 姐姐，标题「新留言」

osascript -e 'display dialog "好狗狗" & return & return & "FROM: 姐姐" buttons {"知道了"} default button 1 with title "新留言" giving up after 60'
