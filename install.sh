#!/bin/sh
# Builds the app around an MP3 file, installs it and starts it, now and at each login.
set -e
[ -f "$1" ] || { echo "usage: $0 SOUND.mp3" >&2; exit 1; }
afinfo "$1" >/dev/null 2>&1 || { echo "$1: not a sound file that this Mac can play" >&2; exit 1; }
src=$(dirname "$0")
label=com.anaveto.white-noise
app="/Applications/White Noise.app"
agent=~/Library/LaunchAgents/$label.plist

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
build="$tmp/White Noise.app"
mkdir -p "$build/Contents/MacOS" "$build/Contents/Resources"
swiftc -O "$src/main.swift" -o "$build/Contents/MacOS/White Noise"
cp "$src/Info.plist" "$build/Contents/"
cp "$1" "$build/Contents/Resources/sound.mp3"
codesign --sign - "$build"

launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true
while launchctl print "gui/$(id -u)/$label" >/dev/null 2>&1; do sleep 0.2; done
rm -rf "$app"
cp -R "$build" "$app"
mkdir -p ~/Library/LaunchAgents
cp "$src/$label.plist" "$agent"
launchctl bootstrap "gui/$(id -u)" "$agent"
