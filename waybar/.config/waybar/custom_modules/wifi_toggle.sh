#!/usr/bin/env bash

set -e

if ! command -v nmcli >/dev/null 2>&1; then
  notify-send -u normal "Wi-Fi" "nmcli not found"
  exit 0
fi

state=$(nmcli radio wifi)
if [[ "$state" == "enabled" ]]; then
  nmcli radio wifi off
  notify-send -u low "Wi-Fi" "Disabled"
else
  nmcli radio wifi on
  notify-send -u low "Wi-Fi" "Enabled"
fi