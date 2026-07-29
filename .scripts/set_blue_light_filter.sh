#!/bin/bash

wl-gammarelay &

sleep 1

while true; do
    HOUR=$(date +%H)
    MIN=$(date +%M)

    TIME=$(echo "$HOUR + $MIN/60" | bc -l)
    HOURS_SINCE=$(echo "$TIME - 6" | bc -l)

    TEMP=$(echo "4500 - ($HOURS_SINCE * 138.89)" | bc -l)

    # clamp
    if (( $(echo "$TEMP > 4500" | bc -l) )); then
        TEMP=4500
    fi

    if (( $(echo "$TEMP < 2000" | bc -l) )); then
        TEMP=2000
    fi

    TEMP_INT=${TEMP%.*}

    busctl --user set-property rs.wl-gammarelay / rs.wl.gammarelay Temperature q $TEMP_INT

    sleep 900
done

# #!/bin/bash

# wl-gammarelay &

# sleep 1

# busctl --user set-property rs.wl-gammarelay / rs.wl.gammarelay Temperature q 2300


