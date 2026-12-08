#!/command/with-contenv bash
# shellcheck shell=bash

# generate prom file for consumption by for example docker-telegraf-adsb
# currently this only has autogain as the other metrics can be generated in docker-telegraf-adsb

OUT=/run/skyaware978/stats.prom
TMP=/run/skyaware978/stats.prom.tmp

# same precedence as the dump978 service script
SDR_GAIN="${DUMP978_SDR_GAIN:-${READSB_SDR_GAIN}}"

function generate() {
    if [[ "${SDR_GAIN,,}" == "autogain" ]]; then
        if [[ -f "$GAIN_VALUE_FILE" ]]; then
            echo "autogain_current_value $(cat "$GAIN_VALUE_FILE")"
        fi
    elif [[ "$SDR_GAIN" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
        # fixed gain: report it, not a gain file left over from an earlier autogain run
        echo "autogain_current_value $SDR_GAIN"
    fi
}

while sleep 60; do
    generate > "$TMP"
    mv -f "$TMP" "$OUT"
done
