#!/usr/bin/env bash

BATTERY=$(pmset -g batt | grep -Eo "\d+%" | cut -d% -f1)
CHARGING=$(pmset -g batt | grep -c "AC Power")

if [[ $BATTERY -lt 20 ]]; then
  ICON=
  COLOR=0xfff38ba8
elif [[ $BATTERY -lt 40 ]]; then
  ICON=
  COLOR=0xfff9e2af
elif [[ $BATTERY -lt 60 ]]; then
  ICON=
  COLOR=0xfff9e2af
elif [[ $BATTERY -lt 80 ]]; then
  ICON=
  COLOR=0xffa6e3a1
else
  ICON=
  COLOR=0xffa6e3a1
fi

if [[ $CHARGING -gt 0 ]]; then
  ICON=
  COLOR=0xff89b4fa
fi

sketchybar --set battery icon="$ICON" icon.color="$COLOR" label="${BATTERY}%"
