#!/bin/sh
# A file that the app could not play is refused before anything is built or installed. Run: sh test_install.sh
cd "$(dirname "$0")" && tmp=$(mktemp -d) && trap 'rm -rf "$tmp"' EXIT
# A stand-in for the compiler ends the installer at the build, so nothing is ever installed here.
mkdir "$tmp/bin" && printf '#!/bin/sh\nexit 9\n' > "$tmp/bin/swiftc" && chmod +x "$tmp/bin/swiftc"
: > "$tmp/empty.mp3"
echo "no sound" > "$tmp/text.mp3"
cp /System/Library/Sounds/Ping.aiff "$tmp/other kind.aiff"
cp /System/Library/Sounds/Ping.aiff "$tmp/other kind.mp3"
for i in 1 2 3; do printf '\377\373\220\000'; head -c 413 /dev/zero; done > "$tmp/three silent frames.mp3"
failed=0
try() { # FILE, EXIT CODE
    said=$(HOME="$tmp" PATH="$tmp/bin:$PATH" sh install.sh "$tmp/$1" 2>&1); code=$?
    [ "$2" = 9 ] && want="" || want="$tmp/$1: not an MP3 file that this Mac can play"
    if [ "$code" = "$2" ] && [ "$said" = "$want" ]; then echo "ok      $1"; else echo "FAILED  $1: exit $code, said: $said"; failed=1; fi
}
try empty.mp3 1
try text.mp3 1
try "other kind.aiff" 1
try "other kind.mp3" 1
try "three silent frames.mp3" 9
exit $failed
