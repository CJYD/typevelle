#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
bundle="../Typevelle.app"
temp="$(mktemp -d)"
mkdir -p "$temp/Typevelle.iconset"
swift scripts/Icon.swift "$temp/Typevelle.iconset"
iconutil -c icns "$temp/Typevelle.iconset" -o "$temp/Typevelle.icns"
mkdir -p "$bundle/Contents/MacOS" "$bundle/Contents/Resources/typevelle"
swiftc -target arm64-apple-macosx14.0 -O -swift-version 5 -parse-as-library desktop/*.swift -o "$bundle/Contents/MacOS/Typevelle"
cp "$temp/Typevelle.icns" "$bundle/Contents/Resources/"
rm -f "$temp/Typevelle.icns" "$temp/Typevelle.iconset/"*.png
rmdir "$temp/Typevelle.iconset" "$temp"
cp typevelle/*.py "$bundle/Contents/Resources/typevelle/"
if test -f .local/lab.json; then
 python3 -c 'import hashlib,json; print(hashlib.sha256(json.load(open(".local/lab.json"))["project"].encode()).hexdigest())' > "$bundle/Contents/Resources/lab.id"
fi
cat > "$bundle/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>local.typevelle.Studio</string>
<key>CFBundleExecutable</key><string>Typevelle</string>
<key>CFBundleIconFile</key><string>Typevelle.icns</string>
<key>CFBundleName</key><string>Typevelle</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.3.0</string>
<key>CFBundleVersion</key><string>3</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
codesign --force --sign - "$bundle"
