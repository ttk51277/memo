#!/bin/bash
# 好狗狗 · macOS 一键版（不依赖 .app 签名，任何 Mac 都能跑）
# 用法：解压后双击本文件；或在终端里 bash 好狗狗-mac.command
cd "$(dirname "$0")"
chmod +x "好狗狗.command" 2>/dev/null
exec bash "好狗狗.command"
