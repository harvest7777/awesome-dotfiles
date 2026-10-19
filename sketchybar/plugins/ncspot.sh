#!/bin/bash

# Shows the current ncspot track, grayed out when paused and hidden when
# stopped. On ncspot_change, plugins/ncspot_watch.py passes STATE, TRACK and
# ARTIST.

PLAYING_COLOR=0xfff5e6dc
PAUSED_COLOR=0x80f5e6dc

[ "$SENDER" = "ncspot_change" ] || exit 0

case "$STATE" in
  playing) color=$PLAYING_COLOR ;;
  paused) color=$PAUSED_COLOR ;;
  *)
    sketchybar --set "$NAME" drawing=off
    exit 0
    ;;
esac

sketchybar --set "$NAME" drawing=on label="$TRACK – $ARTIST" \
  icon.color=$color label.color=$color
