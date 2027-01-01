# White Noise

A Mac menu bar app that plays one sound file in an endless loop, without a gap.

Click the icon to play, and click it again to pause. The app starts at each login, paused. The icon is dimmed while the sound is paused.

## Install

Needs macOS 27 or later and the Xcode Command Line Tools (`xcode-select --install`).

```
git clone https://github.com/anaveto/white-noise-menu-bar && ./white-noise-menu-bar/install.sh SOUND.mp3
```

A file that this Mac cannot play is refused. Test: `sh test_install.sh`.

The script builds the app with a copy of the MP3 file inside, puts it into `/Applications` and starts it. A launch agent starts it at each login, and again if it crashes.

The sound is not in this repository. The author uses "White Noise 50" (60 minutes) from [mc2method.org](https://mc2method.org/white-noise/), which is free for personal use. The loop was tested with the end and the beginning of that file joined into one second: over 20 rounds, no sample sent to the output was lost or added.

## Remove

```
launchctl bootout gui/$(id -u)/com.anaveto.white-noise; rm -r "/Applications/White Noise.app" ~/Library/LaunchAgents/com.anaveto.white-noise.plist
```

## Licence

Public domain under the [Unlicense](LICENSE).
