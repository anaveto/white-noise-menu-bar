#!/bin/sh
# A file that is no sound is refused before anything is built or installed. Run: sh test_install.sh
cd "$(dirname "$0")" && tmp=$(mktemp -d) && trap 'rm -rf "$tmp"' EXIT
# Stand-ins end the installer at its first step, so that nothing is installed if the check is missing.
mkdir "$tmp/bin" && printf '#!/bin/sh\nexit 9\n' > "$tmp/bin/swiftc" && chmod +x "$tmp/bin/swiftc"
echo "no sound" > "$tmp/text.mp3"
said=$(HOME="$tmp" PATH="$tmp/bin:$PATH" sh install.sh "$tmp/text.mp3" 2>&1); code=$?
[ "$code" = 1 ] && [ "$said" = "$tmp/text.mp3: not a sound file that this Mac can play" ] || { echo "FAILED: exit $code, said: $said"; exit 1; }
# A sound goes on to the build.
HOME="$tmp" PATH="$tmp/bin:$PATH" sh install.sh /System/Library/Sounds/Ping.aiff 2>/dev/null; code=$?
[ "$code" = 9 ] || { echo "FAILED: a sound was refused, exit $code"; exit 1; }
echo "ok"
