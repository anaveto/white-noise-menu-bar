#!/bin/sh
# A file that the app could not play is refused before anything is built or installed, and the download installs without a
# compiler, with its own noise or with a file of one's own. Nothing outside a folder of its own is touched. Run: sh test_install.sh
cd "$(dirname "$0")" && tmp=$(mktemp -d) && trap 'rm -rf "$tmp"' EXIT
# A stand-in for the compiler ends the installer at the build; launchctl only writes down what it was told.
mkdir "$tmp/bin" "$tmp/Applications"
printf '#!/bin/sh\nexit 9\n' > "$tmp/bin/swiftc"
printf '#!/bin/sh\necho "$1" >> "$HOME/told"\n[ "$1" != print ]\n' > "$tmp/bin/launchctl"
chmod +x "$tmp/bin/"*
: > "$tmp/empty.mp3"
echo "no sound" > "$tmp/text.mp3"
cp /System/Library/Sounds/Ping.aiff "$tmp/other kind.aiff"
cp /System/Library/Sounds/Ping.aiff "$tmp/other kind.mp3"
for i in 1 2 3; do printf '\377\373\220\000'; head -c 413 /dev/zero; done > "$tmp/three silent frames.mp3"
failed=0
say() { if [ "$1" = ok ]; then echo "ok      $2"; else echo "FAILED  $2: $3"; failed=1; fi; }
run() { said=$(HOME="$tmp" APPLICATIONS="$tmp/Applications" PATH="$tmp/bin:$PATH" sh "$@" 2>&1); code=$?; }
try() { # FILE, EXIT CODE
    run install.sh "$tmp/$1"
    [ "$2" = 9 ] && want="" || want="$tmp/$1: not an MP3 file that this Mac can play"
    [ "$code" = "$2" ] && [ "$said" = "$want" ] && r=ok || r=no
    say $r "$1" "exit $code, said: $said"
}
try empty.mp3 1
try text.mp3 1
try "other kind.aiff" 1
try "other kind.mp3" 1
try "three silent frames.mp3" 9
run install.sh
[ "$code" = 1 ] && r=ok || r=no; say $r "no file, nothing built" "exit $code"

# The download: a folder with a built app and no source.
mkdir -p "$tmp/download/White Noise.app/Contents/MacOS" "$tmp/download/White Noise.app/Contents/Resources"
cp install.sh com.anaveto.white-noise.plist "$tmp/download/"
cp Info.plist "$tmp/download/White Noise.app/Contents/"
cp /usr/bin/true "$tmp/download/White Noise.app/Contents/MacOS/White Noise"
echo "the noise" > "$tmp/download/White Noise.app/Contents/Resources/sound.mp3"
codesign --force --sign - "$tmp/download/White Noise.app" 2>/dev/null
xattr -w com.apple.quarantine "0081;0;Safari;" "$tmp/download/White Noise.app"
there="$tmp/Applications/White Noise.app"
installed() { # NAME, SOUND
    [ "$code" = 0 ] && cmp -s "$2" "$there/Contents/Resources/sound.mp3" && codesign --verify --strict "$there" 2>/dev/null &&
        ! xattr "$there" | grep -q quarantine && [ -f "$tmp/Library/LaunchAgents/com.anaveto.white-noise.plist" ] &&
        [ "$(tail -1 "$tmp/told")" = bootstrap ] && r=ok || r=no
    say $r "$1" "exit $code, said: $said"
}
run "$tmp/download/install.sh"
installed "download with its own noise" "$tmp/download/White Noise.app/Contents/Resources/sound.mp3"
run "$tmp/download/install.sh" "$tmp/three silent frames.mp3"
installed "download with a file of one's own" "$tmp/three silent frames.mp3"
exit $failed
