#!/bin/sh
# noise.sh OUT.mp3: five minutes of pink noise, for the download. The end runs into the beginning: the last
# 5 seconds fade over into the 5 seconds before the first one. Needs ffmpeg.
set -e
pink() { echo "anoisesrc=color=pink:amplitude=0.5:sample_rate=48000:duration=305:seed=$1"; }
ffmpeg -hide_banner -loglevel error -y -f lavfi -i "$(pink 1)" -f lavfi -i "$(pink 2)" -filter_complex "
  [0][1]amerge=inputs=2,highpass=frequency=20,asplit[a][b];
  [a]atrim=start=5,asetpts=PTS-STARTPTS[rest]; [b]atrim=end=5[start];
  [rest][start]acrossfade=duration=5:curve1=qsin:curve2=qsin" -c:a libmp3lame -b:a 128k "$1"
