#!/bin/bash
# Build a universal macOS release from source and check the extracted ZIP.
set -euo pipefail
cd "$(dirname "$0")"
version=$(plutil -extract CFBundleShortVersionString raw Info.plist)
archive="Gongfu-${version}-macOS-universal.zip"
mkdir -p build
work=$(mktemp -d "$PWD/build/package.XXXXXX")
app="$work/Gongfu.app"
contents="$app/Contents"
mkdir -p "$contents/MacOS" "$contents/Resources"
export CLANG_MODULE_CACHE_PATH="$PWD/build/cache"

for arch in arm64 x86_64; do
    swiftc -target "$arch-apple-macosx13.0" -swift-version 6 -O Sources/*.swift -o "$work/$arch"
done
lipo -create "$work/arm64" "$work/x86_64" -output "$contents/MacOS/Gongfu"
cp Info.plist "$contents/"
cp LICENSE "$contents/Resources/"
swiftc -swift-version 6 -parse-as-library Icon.swift -o "$work/Icon"
# The icon generator writes relative to build/Gongfu.iconset.
mkdir -p "$work/build/Gongfu.iconset"
(cd "$work" && ./Icon)
iconutil -c icns "$work/build/Gongfu.iconset" -o "$contents/Resources/Gongfu.icns"
codesign --force --sign - "$app"
ditto -c -k --norsrc --keepParent "$app" "$work/$archive"
ditto -x -k "$work/$archive" "$work/check"
codesign --verify --strict --all-architectures "$work/check/Gongfu.app"
architectures=$(lipo -archs "$work/check/Gongfu.app/Contents/MacOS/Gongfu")
for arch in arm64 x86_64; do
    [[ " $architectures " == *" $arch "* ]] || { echo "Missing $arch" >&2; exit 1; }
done
cmp LICENSE "$work/check/Gongfu.app/Contents/Resources/LICENSE"
mv "$work/$archive" build/
(cd build && shasum -a 256 "$archive" > "$archive.sha256" && shasum -a 256 -c "$archive.sha256")
