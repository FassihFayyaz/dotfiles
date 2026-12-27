#!/usr/bin/env bash
# Fix muted rear green Line Out jack (IEMs/speakers) caused by ALSA Auto-Mute Mode
# when the front-panel headphone jack reports plugged in on Arch Linux.

set -euo pipefail

echo "==> [1/4] Installing alsa-utils and pavucontrol..."
sudo pacman -S --needed alsa-utils pavucontrol

echo "==> [2/4] Finding ALSA card with 'Auto-Mute Mode' and disabling it..."
found=0
for card_dir in /proc/asound/card[0-9]*; do
    [[ -d "$card_dir" ]] || continue
    card="${card_dir##*card}"
    if amixer -c "$card" scontrols 2>/dev/null | grep -q "'Auto-Mute Mode'"; then
        amixer -c "$card" set 'Auto-Mute Mode' Disabled
        found=1
    fi
done

if [[ "$found" -eq 0 ]]; then
    echo "Warning: No ALSA card with an 'Auto-Mute Mode' control was found." >&2
    exit 1
fi

echo "==> [3/4] Saving ALSA state so Auto-Mute stays disabled across reboots..."
sudo alsactl store

echo "==> [4/4] Switching analog Built-in Audio sink to rear Line Out..."
if command -v pactl >/dev/null 2>&1; then
    analog_sink="$(pactl list short sinks | awk '/analog-stereo/ {print $2; exit}')"
    if [[ -n "$analog_sink" ]]; then
        pactl set-default-sink "$analog_sink"
        pactl set-sink-port "$analog_sink" analog-output-lineout || true
        pactl set-sink-mute "$analog_sink" 0
        echo "Default sink set to: $analog_sink (port: analog-output-lineout)"
        echo "Note: Check volume in pavucontrol before playing audio into IEMs."
    else
        echo "Note: No analog-stereo PipeWire/PulseAudio sink found yet; select Line Out in pavucontrol."
    fi
fi

echo
echo "Done! Current Auto-Mute state:"
for card_dir in /proc/asound/card[0-9]*; do
    [[ -d "$card_dir" ]] || continue
    card="${card_dir##*card}"
    if amixer -c "$card" scontrols 2>/dev/null | grep -q "'Auto-Mute Mode'"; then
        echo "--- card $card ---"
        amixer -c "$card" get 'Auto-Mute Mode'
    fi
done
