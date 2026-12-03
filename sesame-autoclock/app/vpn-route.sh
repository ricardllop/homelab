#!/bin/sh
# openconnect --script for Sesame._office_route: bring the tun up and route
# only the office proxy ($OFFICE_ROUTE) through it. Replaces vpn-slice, whose
# route-cache flush needs a writable /proc/sys that Docker doesn't give.
set -e
case "$reason" in
connect)
    # the gateway's MTU black-holes full-size packets (small CONNECTs passed,
    # Chromium's TLS handshake hung); 1200 keeps TCP segments small both ways
    # shortcut: fixed cap, make it an env var if 1200 ever proves too big/small
    mtu="${INTERNAL_IP4_MTU:-1400}"
    [ "$mtu" -gt 1200 ] && mtu=1200
    ip link set dev "$TUNDEV" up mtu "$mtu"
    ip addr add "$INTERNAL_IP4_ADDRESS/32" dev "$TUNDEV"
    ip route replace "$OFFICE_ROUTE/32" dev "$TUNDEV"
    # what the gateway offers, to debug an unreachable proxy
    i=0; nets=""
    while [ "$i" -lt "${CISCO_SPLIT_INC:-0}" ]; do
        eval "nets=\"\$nets \$CISCO_SPLIT_INC_${i}_ADDR/\$CISCO_SPLIT_INC_${i}_MASKLEN\""
        i=$((i + 1))
    done
    echo "vpn-route: $TUNDEV $INTERNAL_IP4_ADDRESS, route $OFFICE_ROUTE;" \
         "gateway DNS: ${INTERNAL_IP4_DNS:-none}; split-include:${nets:- none (full tunnel)}" >&2
    ;;
esac
