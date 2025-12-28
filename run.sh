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
</dict>
</plist>
EOF

# Ad-hoc code sign the app bundle (often required for notifications to register)
echo "Signing app bundle..."
codesign -s - --force --deep WakeUp.app

echo "App bundle created and signed: WakeUp.app"
echo "Running app..."
open WakeUp.app
