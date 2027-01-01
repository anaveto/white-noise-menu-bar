#!/bin/sh
# Installs the app and starts it, now and at each login. With an MP3 file that sound goes into it; from the download it
# needs none, and then plays the noise that is in there. Without a built app beside this script it is built first.
set -e
src=$(dirname "$0")
label=com.anaveto.white-noise
apps="${APPLICATIONS:-/Applications}"   # another folder: only test_install.sh
app="$apps/White Noise.app"
agent=~/Library/LaunchAgents/$label.plist
built="$src/White Noise.app"
[ -f "$1" ] || { [ -z "$1" ] && [ -d "$built" ]; } || { echo "usage: $0 SOUND.mp3" >&2; exit 1; }

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
if [ -n "$1" ]; then
    # Under the name it has in the app: the app reads any other kind of sound as a broken MP3 and ends at its start.
    cp "$1" "$tmp/sound.mp3"
    afinfo "$tmp/sound.mp3" >/dev/null 2>&1 || { echo "$1: not an MP3 file that this Mac can play" >&2; exit 1; }
fi
build="$tmp/White Noise.app"
if [ -d "$built" ]; then
    cp -R "$built" "$build"
    xattr -dr com.apple.quarantine "$build" 2>/dev/null || true
else
    mkdir -p "$build/Contents/MacOS" "$build/Contents/Resources"
    swiftc -O "$src/main.swift" -o "$build/Contents/MacOS/White Noise"
    cp "$src/Info.plist" "$build/Contents/"
fi
if [ -n "$1" ]; then
    cp "$tmp/sound.mp3" "$build/Contents/Resources/"
    codesign --force --sign - "$build"
fi

launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true
while launchctl print "gui/$(id -u)/$label" >/dev/null 2>&1; do sleep 0.2; done
rm -rf "$app"
cp -R "$build" "$app"
mkdir -p ~/Library/LaunchAgents
cp "$src/$label.plist" "$agent"
launchctl bootstrap "gui/$(id -u)" "$agent"
