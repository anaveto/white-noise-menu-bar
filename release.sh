#!/bin/sh
# release.sh: the download, build/White-Noise.zip: the built app with the noise of noise.sh in it, and install.sh.
set -e
cd "$(dirname "$0")"
rm -rf build && app="build/white-noise/White Noise.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
swiftc -O main.swift -o "$app/Contents/MacOS/White Noise"
cp Info.plist "$app/Contents/"
./noise.sh "$app/Contents/Resources/sound.mp3"
codesign --sign - "$app"
cp install.sh com.anaveto.white-noise.plist README.md LICENSE build/white-noise/
ditto -c -k --norsrc --keepParent build/white-noise build/White-Noise.zip
