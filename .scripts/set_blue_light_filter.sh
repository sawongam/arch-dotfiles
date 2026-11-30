#!/bin/bash

PIDFILE="${XDG_RUNTIME_DIR:-/tmp}/blue_light_filter.pid"
echo $$ > "$PIDFILE"

# only start wl-gammarelay if it isn't already running
if ! pgrep -x wl-gammarelay > /dev/null; then
    wl-gammarelay &
    sleep 1
fi

while true; do
    # 10# stops bash reading 08/09 as invalid octal
    HOUR=$((10#$(date +%H)))
    MIN=$((10#$(date +%M)))

    if (( HOUR < 6 )); then
        # night: hold the floor until the 06:00 reset
        TEMP=2500
    else
        TIME=$(echo "$HOUR + $MIN/60" | bc -l)
        HOURS_SINCE=$(echo "$TIME - 6" | bc -l)

        # 6000K at 06:00 -> 2500K at 22:00 (16h => 218.75 K/h), then hold
        TEMP=$(echo "6000 - ($HOURS_SINCE * 218.75)" | bc -l)
    fi

    # clamp
    if (( $(echo "$TEMP > 6000" | bc -l) )); then
        TEMP=6000
    fi

    if (( $(echo "$TEMP < 2500" | bc -l) )); then
        TEMP=2500
    fi

    TEMP_INT=${TEMP%.*}

    busctl --user set-property rs.wl-gammarelay / rs.wl.gammarelay Temperature q $TEMP_INT

    sleep 900
done

# #!/bin/bash

# wl-gammarelay &

# sleep 1

# busctl --user set-property rs.wl-gammarelay / rs.wl.gammarelay Temperature q 2300


