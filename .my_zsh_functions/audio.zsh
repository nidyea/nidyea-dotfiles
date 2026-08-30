#!/usr/bin/env zsh

function audio() {
    local headphones_mac=AC:80:0A:B9:C3:F8
    local soundbar_mac=54:15:89:E6:D1:B3
    local headphones_sink=bluez_output.AC_80_0A_B9_C3_F8.1
    local soundbar_sink=bluez_output.54_15_89_E6_D1_B3.1
    local wired_sink=alsa_output.usb-Focusrite_Scarlett_Solo_4th_Gen_S148QJU3C2961D-00.HiFi__Line1__sink

    case "$1" in
        wireless)
            echo "Connecting headphones..."
            bluetoothctl disconnect $soundbar_mac >/dev/null 2>&1
            bluetoothctl connect $headphones_mac || true
            sleep 1
            pactl set-default-sink $headphones_sink
            _audio_move_streams $headphones_sink
            ;;
        soundbar)
            echo "Connecting soundbar..."
            bluetoothctl disconnect $headphones_mac >/dev/null 2>&1
            bluetoothctl connect $soundbar_mac
            sleep 1
            pactl set-default-sink $soundbar_sink
            _audio_move_streams $soundbar_sink
            ;;
        wired)
            echo "Switching to wired..."
            bluetoothctl disconnect $headphones_mac >/dev/null 2>&1
            bluetoothctl disconnect $soundbar_mac >/dev/null 2>&1
            pactl set-default-sink $wired_sink
            _audio_move_streams $wired_sink
            ;;
        *)
            echo "Usage: audio [wireless|soundbar|wired]"
            ;;
    esac
}

function _audio_move_streams() {
    local sink=$1
    local input
    for input in $(pactl list short sink-inputs | cut -f1); do
        pactl move-sink-input $input $sink
    done
}
