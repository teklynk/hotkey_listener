#!/bin/bash

# pactl list short sinks
#61 alsa_output.usb-SteelSeries_SteelSeries_Arctis_1_Wireless-00.analog-stereo  PipeWire    s16le 2ch 48000Hz   RUNNING
#63 alsa_output.pci-0000_00_1f.3.analog-stereo  PipeWire    s32le 2ch 48000Hz   SUSPENDED

# Set your actual sink names here
SPEAKERS="alsa_output.pci-0000_00_1f.3.analog-stereo"
SPEAKER_PORT="analog-output-lineout"          # rear speakers (verify with: pactl list sinks | grep -A6 Ports:)
HEADSET="alsa_output.usb-SteelSeries_SteelSeries_Arctis_1_Wireless-00.analog-stereo"

move_streams() {
    local sink="$1"
    pactl list short sink-inputs | while read -r input; do
        pactl move-sink-input "$(echo "$input" | cut -f1)" "$sink"
    done
}

switch() {
    local sink="$1" port="${2:-}"
    pactl set-default-sink "$sink"
    [ -n "$port" ] && pactl set-sink-port "$sink" "$port" 2>/dev/null
    move_streams "$sink"
}

# Get the currently active default sink
CURRENT_SINK=$(pactl get-default-sink)

if [ "$CURRENT_SINK" = "$SPEAKERS" ]; then
    switch "$HEADSET"
    echo "Switched to headset"
    play /usr/share/mint-artwork/sounds/plug.oga
    notify-send "Switched to headset"
else
    # Force Line Out port so wired earbuds on the front jack don't hijack output
    switch "$SPEAKERS" "$SPEAKER_PORT"
    echo "Switched to speakers"
    play /usr/share/mint-artwork/sounds/plug.oga
    notify-send "Switched to speakers"
fi