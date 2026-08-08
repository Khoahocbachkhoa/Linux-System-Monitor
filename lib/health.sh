#!/bin/bash

# Lấy thông tin hệ điều hành và kiến trúc máy tính
if [ -f /etc/os-release ]; then 
    source /etc/os-release
    OS_INFO="$NAME $(uname -m)"
else
    OS_INFO="$(uname -s) $(uname -m)"
fi

# Lấy thông tin kernel
KERNEL_INFO="$(uname) $(uname -r)"

# Lấy uptime dạng ngày, giờ
UPTIME="$(uptime -p | sed 's/up //' | cut -d',' -f1,2)"

# Thời gian hiện tại, ví dụ: 2026-08-08 17:42:31
CURRENT_TIME=$(date "+%Y-%m-%d %H:%M:%S")

check_system() {
    printf "\nSystem\n"
    echo   "--------------------------------------------------"

    printf "Hostname     : $HOSTNAME\n"
    printf "OS           : $OS_INFO\n"
    printf "Kernel       : $KERNEL_INFO\n"
    printf "Uptime       : $UPTIME\n"
    printf "Current time : $CURRENT_TIME\n"
}

health_check() {
    echo "=================================================="
    echo "             LINUX QUICK HEALTH CHECK             "
    echo "=================================================="

    check_system

    return
}