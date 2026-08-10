#!/bin/bash

# Network

check_network() {
    read DEFAULT_IFACE IPV4 GATEWAY < <(
        ip route show default | \
        awk '{print $5,$9,$3}'
    )

    # check dns
    if ping -c 1 google.com &> /dev/null; then
        DNS_STATUS="OK"
    else 
        DNS_STATUS="Cannot resolve "google.com""
    fi

    # check internet
    if ping -c 1 8.8.8.8 &> /dev/null; then
        INT_STATUS="OK"
    else 
        INT_STATUS="NOT AVAILABLE"
    fi

    printf "\nNetwork\n"
    echo   "--------------------------------------------------"
    printf "Interface       : %s\n" "$DEFAULT_IFACE"
    printf "IPV4            : %s\n" "$IPV4"
    printf "Gateway         : %s\n" "$GATEWAY"
    printf "DNS             : %s\n" "$DNS_STATUS"
    printf "Internet        : %s\n" "$INT_STATUS"

    printf "\nPorts\n"
    echo   "--------------------------------------------------"

    # ss -lntupH | awk '
    #     {
    #         proto = toupper($1)
    #         state = $2

    #         split($5, addr, ":")
    #         port = addr[length(addr)]



    #         printf "%s\t%s\t%s\t%s\t%s\n", proto, $5, port, state, $NF
    #     }'

    ss -lntup

    return
}