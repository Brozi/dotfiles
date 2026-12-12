#!/usr/bin/env bash

# Poll frequently enough to stay ahead of short idle timers (e.g., 30s tests).
POLL_INTERVAL=10

is_audio_playing() {
  # Check active PipeWire/PulseAudio streams first (catches non-MPRIS apps too).
  if LC_ALL=C pactl list sink-inputs 2>/dev/null | grep -q "State: RUNNING"; then
    return 0
  fi
  # Fallback to all MPRIS players in case a player reports Playing without an active sink-input.
  playerctl -a status 2>/dev/null | grep -qx "Playing"
}

while true; do
  if is_audio_playing; then
    # Synthesize a zero-net-offset pointer event so X11 updates lastDeviceEventTime
    # (which xidlehook/XScreenSaverQueryInfo reads), plus reset X11 screensaver/DPMS.
    xdotool mousemove_relative -- 1 0
    xdotool mousemove_relative -- -1 0
    xset s reset
  fi
  sleep "$POLL_INTERVAL"
done
