#!/usr/bin/env bash

# Poll frequently enough to stay ahead of short idle timers (e.g., 30s tests).
POLL_INTERVAL=60

is_teams_audio_playing() {
  local line pid
  while IFS= read -r line; do
    if [[ "$line" == "MATCH" ]]; then
      return 0
    fi
    pid="$line"
    if [[ -n "$pid" && -r "/proc/$pid/cmdline" ]] &&
      tr '\0' ' ' <"/proc/$pid/cmdline" 2>/dev/null | grep -qiE 'teams[-_ ]?for[-_ ]?linux'; then
      return 0
    fi
  done < <(
    LC_ALL=C pactl list sink-inputs 2>/dev/null | awk '
      function emit() {
        if (!(has_state ? state_running : corked_no)) return
        if (is_teams) {
          print "MATCH"
          matched = 1
          exit
        }
        if (pid != "") {
          print pid
        }
      }
      /^Sink Input #[0-9]+/ {
        emit()
        has_state = 0
        state_running = 0
        corked_no = 0
        is_teams = 0
        pid = ""
        next
      }
      {
        line = tolower($0)
        if (line ~ /^[ \t]*corked:[ \t]*no[ \t]*$/) {
          corked_no = 1
        } else if (line ~ /^[ \t]*state:[ \t]*/) {
          has_state = 1
          if (line ~ /^[ \t]*state:[ \t]*running[ \t]*$/) {
            state_running = 1
          }
        } else if (line ~ /^[ \t]*(application\.(name|process\.binary|id)|node\.name|pipewire\.access\.portal\.app_id)[ \t]*=[ \t]*".*(teams[-_ ]?for[-_ ]?linux|microsoft teams).*"/) {
          is_teams = 1
        } else if (line ~ /^[ \t]*application\.process\.id[ \t]*=[ \t]*"[0-9]+"/) {
          pid = $0
          sub(/^[^"]*"/, "", pid)
          sub(/".*$/, "", pid)
        }
      }
      END {
        if (!matched) emit()
      }
    '
  )
  return 1
}

is_audio_playing() {
  # Check for an active teams-for-linux PipeWire/PulseAudio stream first.
  if is_teams_audio_playing; then
    return 0
  fi
  # Check other active PipeWire/PulseAudio streams (catches non-MPRIS apps too).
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
