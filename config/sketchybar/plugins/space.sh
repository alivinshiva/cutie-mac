#!/usr/bin/env bash

SID=$(yabai -m query --spaces --space | jq '.index')
if [[ $SID == "" ]]; then
  sketchybar --set space.$1 background.color=0x40313244
else
  sketchybar --set space.$SID background.color=0xff45475a
fi
