#!/usr/bin/env bash
# Setup RNNoise with the Noctalia Mic Denoise plugin on a fresh Arch Linux install.
#
# Tip: To set your USB microphone as the fallback when denoise is toggled off,
# set `hardware_source` in the Mic Denoise plugin settings to:
#   alsa_input.usb-DCMT_Technology_USB_Condenser_Microphone_214b206000000178-00.pro-input-0

set -euo pipefail

PLUGIN_ID="goldesquemoon/mic-denoise"
PIPEWIRE_CONF="$HOME/.config/pipewire/pipewire.conf.d/50-mic-denoise.conf"

echo "==> [1/4] Installing PipeWire, RNNoise LADSPA plugin, and libpulse..."
sudo pacman -S --needed pipewire pipewire-pulse wireplumber noise-suppression-for-voice libpulse

echo "==> [2/4] Enabling Noctalia Mic Denoise plugin ($PLUGIN_ID)..."
if command -v noctalia >/dev/null 2>&1; then
    if ! noctalia msg plugins enable "$PLUGIN_ID" 2>/dev/null; then
        echo "Could not auto-enable via CLI. Open Noctalia Settings -> Plugins -> Store,"
        echo "install & enable 'Mic Denoise' ($PLUGIN_ID), then press Enter to continue."
        read -r
    fi
else
    echo "Noctalia CLI not found. Install & enable 'Mic Denoise' ($PLUGIN_ID) in"
    echo "Noctalia Settings -> Plugins -> Store, then press Enter to continue."
    read -r
fi

if [[ ! -f "$PIPEWIRE_CONF" ]]; then
    echo "Warning: $PIPEWIRE_CONF not found yet."
    echo "Make sure Mic Denoise ($PLUGIN_ID) is installed and enabled in Noctalia,"
    echo "then press Enter to continue (or Ctrl+C to abort)."
    read -r
fi

echo "==> [3/4] Restarting PipeWire user services..."
systemctl --user restart pipewire.service pipewire-pulse.service wireplumber.service
sleep 2

echo "==> [4/4] Verifying RNNoise source..."
if pactl list short sources | grep -i rnnoise; then
    echo "RNNoise source is active."
else
    echo "Error: rnnoise_source not found in 'pactl list short sources'." >&2
    exit 1
fi

echo
echo "Current default source: $(pactl get-default-source)"
echo
echo "Useful commands:"
echo "  Toggle denoise:  noctalia msg plugin ${PLUGIN_ID}:state all toggle"
echo "  Active mic:      pactl get-default-source"
echo "  Fallback tip:    Set hardware_source in plugin settings to:"
echo "                   alsa_input.usb-DCMT_Technology_USB_Condenser_Microphone_214b206000000178-00.pro-input-0"
