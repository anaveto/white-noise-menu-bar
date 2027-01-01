# White Noise

A Mac menu bar app that plays one sound file in an endless loop, without a gap.

Click the icon to play, and click it again to pause. The app starts at each login, paused. The icon is dimmed while the sound is paused.

## Install

Needs macOS 27.2 or later on Apple silicon.

Download [White-Noise.zip](https://github.com/anaveto/white-noise-menu-bar/releases/latest/download/White-Noise.zip), unzip it, and in Terminal run

```
sh ~/Downloads/white-noise/install.sh
```

It plays five minutes of pink noise, made by `noise.sh`, in a loop without a seam. For a sound of your own, name its MP3 file behind the command: `sh ~/Downloads/white-noise/install.sh SOUND.mp3`. A file that is no MP3 is refused.

The script puts the app into `/Applications` and starts it. A launch agent starts it at each login, and again if it crashes. The app is not notarised by Apple, which takes a paid developer account; the script takes off the mark that macOS puts on downloads, so that it starts.

With a clone of this repository, `./install.sh SOUND.mp3` builds the app itself (Xcode Command Line Tools: `xcode-select --install`).

The author uses "White Noise 50" (60 minutes) from [mc2method.org](https://mc2method.org/white-noise/), which is free for personal use and therefore not in the download.

## Remove

```
launchctl bootout gui/$(id -u)/com.anaveto.white-noise; rm -r "/Applications/White Noise.app" ~/Library/LaunchAgents/com.anaveto.white-noise.plist
```

## What holds here

- no gap and no lost sample where the sound starts over; measured with the end and the beginning of an hour-long file joined into one second, over 20 rounds, every sample sent to the output against the file; 2026-12-26: 0 lost, 0 added, met
- the noise in the download has no seam; measured by `python3 test_noise.py`; 2027-01-01: 4 of 4, met
- a file that the app could not play never replaces a working app, and the download installs without a compiler; measured by `sh test_install.sh`; 2027-01-01: 8 of 8, met

## Licence

Public domain under the [Unlicense](LICENSE).
