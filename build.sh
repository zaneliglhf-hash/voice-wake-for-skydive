#!/bin/sh
set -eu
umask 077
cd "$(dirname "$0")"
if [ "$(uname -s)" != Darwin ] || [ "$(uname -r | cut -d. -f1)" -lt 25 ]; then
    echo 'Requires macOS 26 or later.' >&2
    exit 1
fi
/usr/bin/xcrun --find swiftc >/dev/null
/usr/bin/plutil -lint Sources/Info.plist
out=$(/usr/bin/mktemp -d ./build.XXXXXXXX)
app="$out/Jarvis for Skydive.app"
mkdir -p "$app/Contents/MacOS"
cp Sources/Info.plist "$app/Contents/Info.plist"
/usr/bin/xcrun swiftc -O Sources/SkydiveVoice.swift -o "$app/Contents/MacOS/SkydiveVoice"
/usr/bin/codesign --force --sign - "$app"
/usr/bin/codesign --verify --strict --verbose=2 "$app"
printf 'Built %s\n' "$app"
