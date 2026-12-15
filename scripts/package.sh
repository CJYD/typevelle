#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
scripts/test.sh
scripts/build.sh
app="dist/Typevelle.app"
version="$(plutil -extract CFBundleShortVersionString raw "$app/Contents/Info.plist")"
zip="dist/Typevelle-$version-macOS-arm64.zip"
plutil -lint "$app/Contents/Info.plist"
codesign --verify --strict --deep "$app"
file "$app/Contents/MacOS/Typevelle" | grep arm64
ditto -c -k --norsrc --keepParent "$app" "$zip"
unzip -tq "$zip"
stage="$(mktemp -d)"
mkdir "$stage/Applications" "$stage/Trash"
ditto -x -k "$zip" "$stage/unpacked"
target="$stage/Applications/Typevelle.app"
test ! -e "$target"
ditto "$stage/unpacked/Typevelle.app" "$target"
codesign --verify --strict --deep "$target"
diff -qr "$app/Contents" "$target/Contents"
test "$(plutil -extract CFBundleIdentifier raw "$target/Contents/Info.plist")" = local.typevelle.Studio
"$target/Contents/MacOS/Typevelle" --self-test
mv "$target" "$stage/Trash/"
test ! -e "$target"
codesign --verify --strict --deep "$stage/Trash/Typevelle.app"
echo "Verified install and reversible removal in $stage"
(cd dist && shasum -a 256 "$(basename "$zip")" > "$(basename "$zip").sha256")
