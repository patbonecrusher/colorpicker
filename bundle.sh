#!/bin/bash
set -e

APP="ColorPicker.app"
CONTENTS="$APP/Contents"

echo "==> Building release binary..."
swift build -c release 2>&1

echo "==> Generating app icon..."
swift generate_icon.swift
iconutil -c icns ColorPicker.iconset -o ColorPicker.icns

echo "==> Creating app bundle..."
rm -rf "$APP"
mkdir -p "$CONTENTS/MacOS"
mkdir -p "$CONTENTS/Resources"

cp .build/release/ColorPicker "$CONTENTS/MacOS/ColorPicker"
cp ColorPicker.icns "$CONTENTS/Resources/ColorPicker.icns"

cat > "$CONTENTS/Info.plist" << 'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleDisplayName</key>
    <string>Color Picker</string>
    <key>CFBundleExecutable</key>
    <string>ColorPicker</string>
    <key>CFBundleIconFile</key>
    <string>ColorPicker</string>
    <key>CFBundleIdentifier</key>
    <string>com.patrick.colorpicker</string>
    <key>CFBundleName</key>
    <string>Color Picker</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
PLIST

echo "==> Signing app..."
codesign --force --options runtime --sign "Developer ID Application: Patrick Laplante (VZU8A7CZL3)" --deep "$APP"
codesign -vvv "$APP"

# Clean up temp files
rm -rf ColorPicker.iconset ColorPicker.icns

if [ "$1" = "--notarize" ]; then
    echo "==> Creating zip for notarization..."
    ditto -c -k --keepParent "$APP" ColorPicker.zip

    echo "==> Submitting for notarization..."
    xcrun notarytool submit ColorPicker.zip \
        --keychain-profile "notarize-profile" \
        --wait

    echo "==> Stapling notarization ticket..."
    xcrun stapler staple "$APP"

    rm -f ColorPicker.zip
    echo ""
    echo "==> Done! App is signed, notarized, and stapled."
else
    echo ""
    echo "==> Done! App is signed with Developer ID."
    echo "    To also notarize, run: ./bundle.sh --notarize"
fi

echo "    Run with: open $APP"
echo "    Or copy to /Applications: cp -r $APP /Applications/"
