#!/bin/bash
# Bypass EasyEffects when headphones are plugged in, so processing
# applies to the built-in speakers only. Speakers and headphones share
# one PipeWire sink on this machine, so we key off the codec jack control.
CARD=0
SCHEMA=com.github.wwmm.easyeffects

apply() {
    if amixer -c "$CARD" cget iface=CARD,name='Headphone Jack' 2>/dev/null \
        | grep -q 'values=on'; then
        gsettings set "$SCHEMA" bypass true
    else
        gsettings set "$SCHEMA" bypass false
    fi
}

apply
alsactl monitor "hw:$CARD" | while read -r _; do apply; done
