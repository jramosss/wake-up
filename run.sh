#!/bin/bash

# Clean and Build the project
rm -rf WakeUp.app
swift build

# Get binary path
BIN_PATH=$(swift build --show-bin-path)

# Create bundle structure
mkdir -p WakeUp.app/Contents/MacOS
mkdir -p WakeUp.app/Contents/Resources

# Copy binary
cp "$BIN_PATH/WakeUp" WakeUp.app/Contents/MacOS/

# Create App Icon if icon.png exists
if [ -f "icon.png" ]; then
    echo "Creating AppIcon.icns from icon.png..."
    mkdir -p AppIcon.iconset
    sips -z 16 16     icon.png --out AppIcon.iconset/icon_16x16.png > /dev/null 2>&1
    sips -z 32 32     icon.png --out AppIcon.iconset/icon_16x16@2x.png > /dev/null 2>&1
    sips -z 32 32     icon.png --out AppIcon.iconset/icon_32x32.png > /dev/null 2>&1
    sips -z 64 64     icon.png --out AppIcon.iconset/icon_32x32@2x.png > /dev/null 2>&1
    sips -z 128 128   icon.png --out AppIcon.iconset/icon_128x128.png > /dev/null 2>&1
    sips -z 256 256   icon.png --out AppIcon.iconset/icon_128x128@2x.png > /dev/null 2>&1
    sips -z 256 256   icon.png --out AppIcon.iconset/icon_256x256.png > /dev/null 2>&1
    sips -z 512 512   icon.png --out AppIcon.iconset/icon_256x256@2x.png > /dev/null 2>&1
    sips -z 512 512   icon.png --out AppIcon.iconset/icon_512x512.png > /dev/null 2>&1
    sips -z 1024 1024 icon.png --out AppIcon.iconset/icon_512x512@2x.png > /dev/null 2>&1
    iconutil -c icns AppIcon.iconset
    cp AppIcon.icns WakeUp.app/Contents/Resources/
    rm -rf AppIcon.iconset AppIcon.icns
fi

# Create Info.plist
cat <<EOF > WakeUp.app/Contents/Info.plist
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>WakeUp</string>
    <key>CFBundleIdentifier</key>
    <string>com.chuls.wake-up.stretch</string>
    <key>CFBundleName</key>
    <string>Wake Up</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.1</string>
    <key>LSMinimumSystemVersion</key>
    <string>12.0</string>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
</dict>
</plist>
EOF

# Ad-hoc code sign the app bundle (often required for notifications to register)
echo "Signing app bundle..."
codesign -s - --force --deep WakeUp.app

echo "App bundle created and signed: WakeUp.app"
echo "Running app..."
open WakeUp.app
