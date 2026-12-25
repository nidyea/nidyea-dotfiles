#!/usr/bin/env zsh

function audio() {
    local headphones_mac=AC:80:0A:B9:C3:F8
    local soundbar_mac=54:15:89:E6:D1:B3
    local headphones_sink=bluez_output.AC_80_0A_B9_C3_F8.1
    local soundbar_sink=bluez_output.54_15_89_E6_D1_B3.1
    local wired_sink=alsa_output.pci-0000_c3_00.6.HiFi__Speaker__sink

    case "$1" in
        wireless)
            bluetoothctl disconnect $soundbar_mac >/dev/null 2>&1
            _audio_connect "Wireless Headphones" $headphones_mac $headphones_sink || return 1
            pactl set-default-sink $headphones_sink
            _audio_move_streams $headphones_sink
            ;;
        soundbar)
            bluetoothctl disconnect $headphones_mac >/dev/null 2>&1
            _audio_connect Soundbar $soundbar_mac $soundbar_sink || return 1
            pactl set-default-sink $soundbar_sink
            _audio_move_streams $soundbar_sink
            ;;
        speaker|wired)
            echo "Switching to speakers..."
            bluetoothctl disconnect $headphones_mac >/dev/null 2>&1
            bluetoothctl disconnect $soundbar_mac >/dev/null 2>&1
            pactl set-default-sink $wired_sink
            pactl set-sink-mute "$wired_sink" 1
            _audio_move_streams $wired_sink
            echo "Connection seccessful!"
            ;;
        *)
            echo "Usage: audio [wireless|soundbar|speaker]"
            ;;
    esac
}

# Usage: _audio_connect <name> <mac> <sink>
function _audio_connect() {
    local name=$1 mac=$2 sink=$3 i

    echo "Attempting to connect to $name..."

    if ! bluetoothctl connect $mac 2>&1 | grep -q "Connection successful"; then
        echo "Failed to connect to $name (device off or out of range?)" >&2
        return 1
    fi

    # Connected, now wait up to 10s for the sink to show up
    for i in {1..20}; do
        if pactl list short sinks | cut -f2 | grep -qx "$sink"; then
            echo "Connection successful!"
            return 0
        fi
        sleep 0.5
    done

    echo "Connected to $name but its audio sink ($sink) never appeared" >&2
    return 1
}

function _audio_move_streams() {
    local sink=$1
    local input
    for input in $(pactl list short sink-inputs | cut -f1); do
        pactl move-sink-input $input $sink
    done
}
