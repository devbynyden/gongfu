#!/bin/bash
set -eu
cd "$(dirname "$0")"
app=build/Gongfu.app/Contents
mkdir -p "$app/MacOS" "$app/Resources" build/Gongfu.iconset
export CLANG_MODULE_CACHE_PATH="$PWD/build/cache"
flags=(-target "$(uname -m)-apple-macosx13.0" -swift-version 6)
swiftc "${flags[@]}" -O Sources/*.swift -o "$app/MacOS/Gongfu"
cp Info.plist "$app/"
swiftc "${flags[@]}" -parse-as-library Icon.swift -o build/Icon
build/Icon Artwork/Ink.png build/Gongfu.iconset
iconutil -c icns build/Gongfu.iconset -o "$app/Resources/Gongfu.icns"
codesign --force --sign - build/Gongfu.app
codesign --verify --strict build/Gongfu.app
if [[ ${1:-} == test ]]; then
    swiftc "${flags[@]}" -D CHECK Sources/*.swift Tests/Checks.swift -o build/Checks
    build/Checks
fi
