#!/bin/bash
# 重新编译 macOS 原生弹窗程序「好狗狗.app」
set -e
cd "$(dirname "$0")"
APP="好狗狗.app"
mkdir -p "$APP/Contents/MacOS"
cat > "$APP/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>好狗狗</string>
  <key>CFBundleDisplayName</key><string>好狗狗</string>
  <key>CFBundleIdentifier</key><string>local.haogougou.popup</string>
  <key>CFBundleVersion</key><string>1.0</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>CFBundleExecutable</key><string>haogougou</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>LSMinimumSystemVersion</key><string>10.13</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>LSUIElement</key><false/>
</dict>
</plist>
EOF
clang -fobjc-arc -framework Cocoa -framework AVFoundation -O2 main.m -o "$APP/Contents/MacOS/haogougou"
codesign --force --deep -s - "$APP" 2>/dev/null || true
echo "已生成 $APP"
