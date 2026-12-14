#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
bundle="../Typevelle.app"
mkdir -p "$bundle/Contents/MacOS" "$bundle/Contents/Resources/typevelle"
swiftc -O -swift-version 5 -parse-as-library desktop/*.swift -o "$bundle/Contents/MacOS/Typevelle"
cp typevelle/*.py "$bundle/Contents/Resources/typevelle/"
if test -f .local/lab.json; then
 python3 -c 'import json; print(json.load(open(".local/lab.json"))["project"])' > "$bundle/Contents/Resources/lab.id"
fi
cat > "$bundle/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>local.typevelle.Studio</string>
<key>CFBundleExecutable</key><string>Typevelle</string>
<key>CFBundleName</key><string>Typevelle</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.2.0</string>
<key>CFBundleVersion</key><string>2</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
codesign --force --sign - "$bundle"
