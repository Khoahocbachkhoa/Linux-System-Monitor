#!/bin/bash

# === OS === 

if [ -f /etc/os-release ]; then 
    source /etc/os-release
    OS_INFO="$NAME $(uname -m)"
else
    OS_INFO="$(uname -s) $(uname -m)"
fi

KERNEL_INFO="$(uname) $(uname -r)"

UPTIME="$(uptime -p | sed 's/up //' | cut -d',' -f1,2)"

CURRENT_TIME=$(date "+%Y-%m-%d %H:%M:%S")

check_system() {
    printf "\nSystem\n"
    echo   "--------------------------------------------------"

    printf "Hostname        :   $HOSTNAME\n"
    printf "OS              :   $OS_INFO\n"
    printf "Kernel          :   $KERNEL_INFO\n"
    printf "Uptime          :   $UPTIME\n"
    printf "Current time    :   $CURRENT_TIME\n"
}





# === CPU ===

CPU_CORE=$(nproc)

read LOAD_1m LOAD_5m LOAD_15m _ < /proc/loadavg

cpu_usage() {
    read cpu user nice system idle iowait irq softirq steal guest guest_nice < /proc/stat

    idle1=$((idle + iowait))
    total1=$((user + nice + system + idle + iowait + irq + softirq + steal))

    sleep 0.5

    read cpu user nice system idle iowait irq softirq steal guest guest_nice < /proc/stat

    idle2=$((idle + iowait))
    total2=$((user + nice + system + idle + iowait + irq + softirq + steal))

    idle_delta=$((idle2 - idle1))
    total_delta=$((total2 - total1))

    if (( total_delta == 0 )); then
        echo "N/A"
        return
    fi

    usage=$((100 * (total_delta - idle_delta) / total_delta))

    printf "%s%%\n" "$usage"
}

CPU_USAGE=$(cpu_usage)

cpu_status() {
    local usage=${CPU_USAGE%\%}

    if [ $usage -lt $CPU_WARNING ]; then
        echo "OK"
    elif [ $usage -lt $CPU_CRITICAL ]; then
        echo "WARNING"
    else
        echo "CRITICAL"
    fi
}

CPU_STATUS=$(cpu_status)

check_cpu() {
    printf "\nCPU\n"
    echo   "--------------------------------------------------"

    printf "CPU cores       :   $CPU_CORE\n"
    printf "Load averange   :   $LOAD_1m $LOAD_5m $LOAD_15m\n"
    printf "CPU usage       :   %s\n" "$CPU_USAGE"
    printf "Status          :   $CPU_STATUS\n"
}





# === Memory ===

check_memory() {
    return
}





# === Summary ===

health_check() {
    echo "=================================================="
    echo "             LINUX QUICK HEALTH CHECK             "
    echo "=================================================="

    check_system

    check_cpu

    return
}