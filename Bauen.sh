#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
cd source
mkdir -p build
BIN=$PWD/build/SearchDE
MODULES=.build/arm64-apple-macosx/release/Modules
if [[ ! -f "$MODULES/SearchPluginAPI.swiftmodule" ]]; then
 swift build --build-system native --arch arm64 -j 2 -c release --target SearchPluginAPI
fi
swiftc -parse-as-library -target arm64-apple-macosx14.0 -swift-version 5 -whole-module-optimization -num-threads 2 -module-name Search -I "$MODULES" -Onone -suppress-warnings -module-cache-path "$PWD/.build/arm64-apple-macosx/release/ModuleCache" -o "$BIN" Sources/Search/*.swift .build/arm64-apple-macosx/release/SearchPluginAPI.build/PluginAPI.swift.o
sed -e '/^swift build .*--product Search$/d' -e 's|^BINARY=.*|BINARY="$PWD/build/SearchDE"|' build.sh > assemble.sh
/bin/bash assemble.sh release

# Cloud-Ordner können nachträglich Finder-Attribute an .app-Pakete hängen.
ROOT="$HOME/Library/Developer/Search-Deutsch/Builds"
mkdir -p "$ROOT"
DEST="$(mktemp -d "$ROOT/build.XXXXXXXX")/Search Deutsch.app"
ditto --noextattr --norsrc --noacl 'build/SearchDeutsch-signed' "$DEST"
codesign --verify --deep --strict "$DEST"
printf 'Geprüfte App in %s\n' "$DEST"
