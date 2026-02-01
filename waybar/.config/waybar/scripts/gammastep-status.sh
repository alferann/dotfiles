#!/bin/bash
if pgrep -x gammastep > /dev/null; then
    hour=$(date +%H)
    lat="43.3"
    long="-0.366667"
    if [ $hour -ge 6 ] && [ $hour -lt 8 ]; then
        icon="🌅"; status="Sunrise"
    elif [ $hour -ge 8 ] && [ $hour -lt 18 ]; then
        icon="☀️"; status="Day"
    elif [ $hour -ge 18 ] && [ $hour -lt 20 ]; then
        icon="🌇"; status="Sunset"
    else
        icon="🌙"; status="Night"
    fi
    echo "{\"text\":\"$icon $lat:$long\",\"class\":\"$status\",\"tooltip\":\"Gammastep: $status\"}"
else
    echo '{"text":"☀️ OFF","class":"off","tooltip":"Click to enable"}'
fi
