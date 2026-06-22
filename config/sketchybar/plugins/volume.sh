#!/usr/bin/env bash

VOLUME=$(osascript -e "output volume of (get volume settings)")
MUTED=$(osascript -e "output muted of (get volume settings)")

if [[ $MUTED == "true" ]]; then
  sketchybar --set volume icon= icon.color=0xfff38ba8
else
  sketchybar --set volume icon= icon.color=0xff89b4fa
fi
