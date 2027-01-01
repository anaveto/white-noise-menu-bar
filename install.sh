#!/bin/sh
# Builds the app around an MP3 file, installs it and starts it, now and at each login.
set -e
[ -f "$1" ] || { echo "usage: $0 SOUND.mp3" >&2; exit 1; }
src=$(dirname "$0")
label=com.anaveto.white-noise
app="/Applications/White Noise.app"
agent=~/Library/LaunchAgents/$label.plist

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# Under the name it has in the app: the app reads any other kind of sound as a broken MP3 and ends at its start.
cp "$1" "$tmp/sound.mp3"
afinfo "$tmp/sound.mp3" >/dev/null 2>&1 || { echo "$1: not an MP3 file that this Mac can play" >&2; exit 1; }
build="$tmp/White Noise.app"
mkdir -p "$build/Contents/MacOS" "$build/Contents/Resources"
swiftc -O "$src/main.swift" -o "$build/Contents/MacOS/White Noise"
cp "$src/Info.plist" "$build/Contents/"
cp "$tmp/sound.mp3" "$build/Contents/Resources/"
codesign --sign - "$build"

launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true
while launchctl print "gui/$(id -u)/$label" >/dev/null 2>&1; do sleep 0.2; done
rm -rf "$app"
cp -R "$build" "$app"
mkdir -p ~/Library/LaunchAgents
cp "$src/$label.plist" "$agent"
launchctl bootstrap "gui/$(id -u)" "$agent"
