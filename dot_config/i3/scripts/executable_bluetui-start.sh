#!/usr/bin/env bash

# Only unblock if actually soft-blocked (avoids hammering rfkill on every i3 reload)
if rfkill -n -o SOFT list bluetooth 2>/dev/null | grep -qx "blocked"; then
  rfkill unblock bluetooth
  sleep 1
fi

# Check if bluetui is already running so we don't spawn duplicates
if ! pgrep -f '^kitty --class bluetui-scrtch' >/dev/null; then
  # 1. Launch bluetui in the background
  kitty --class 'bluetui-scrtch' bluetui &

  # 2. Wait up to ~8s for a controller to be visible to BlueZ, then ensure it is powered off
  for _ in {1..16}; do
    if bluetoothctl show >/dev/null 2>&1; then
      sleep 1
      bluetoothctl power off >/dev/null 2>&1
      break
    fi
    sleep 0.5
  done
fi
