#!/usr/bin/env bash

INFO="$(yabai -m query --windows --window | jq -r '.app')"
sketchybar --set front_app label="$INFO"
