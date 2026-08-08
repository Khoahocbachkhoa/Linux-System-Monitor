#!/bin/bash

if [ -f /etc/os-release ]; then 
    source /etc/os-release
    OS_INFO="$NAME $(uname -m)"
else
    OS_INFO="$(uname -s) $(uname -m)"
fi

KERNEL_INFO="$(uname) $(uname -r)"