#!/usr/bin/env bash

TEMP="${1:-3000}"

busctl --user set-property \
    rs.wl-gammarelay \
    / \
    rs.wl.gammarelay \
    Temperature q \
    "$TEMP"