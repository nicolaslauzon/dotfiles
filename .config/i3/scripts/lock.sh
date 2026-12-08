#!/bin/sh
# Blurred screenshot with Obelix centered on each monitor.
# (Charlie version: lock.sh.charlie)
# POSIX sh: i3 runs this with `sh`, not bash.
shot=/tmp/locking_screen.png
img=/tmp/screen.png
obelix=~/.config/i3/obelix.png

scrot -o "$shot"
# One composite per monitor, at that monitor's center (image is 271x369).
geoms=$(xrandr --listmonitors | awk 'NR>1 {split($3,a,/[x+\/]/); printf "+%d+%d\n", a[5]+a[1]/2-135, a[6]+a[3]/2-184}')
set -- "$shot" -blur 0x8
for g in $geoms; do
  set -- "$@" "$obelix" -gravity NorthWest -geometry "$g" -composite
done
convert "$@" "$img"

i3lock -i "$img"
rm -f "$shot" "$img"
