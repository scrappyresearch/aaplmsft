#!/bin/bash
set -e

echo "Building..."
swift build -c release 2>&1

APP="aaplmsft.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
mkdir -p "$APP/Contents/Resources"

# Copy executable
cp .build/release/aaplmsft "$APP/Contents/MacOS/aaplmsft"

# Write Info.plist
cat > "$APP/Contents/Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleIdentifier</key>
    <string>com.aaplmsft.app</string>
    <key>CFBundleName</key>
    <string>aaplmsft</string>
    <key>CFBundleDisplayName</key>
    <string>Stock Tracker</string>
    <key>CFBundleExecutable</key>
    <string>aaplmsft</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
</dict>
</plist>
EOF

# Compile and copy app icon
if [ -d "Sources/aaplmsft/Assets.xcassets" ]; then
    xcrun actool \
        --output-format human-readable-text \
        --notices --warnings \
        --platform macosx \
        --minimum-deployment-target 13.0 \
        --compile "$APP/Contents/Resources" \
        Sources/aaplmsft/Assets.xcassets 2>/dev/null || true
fi

echo "Done → $APP"
