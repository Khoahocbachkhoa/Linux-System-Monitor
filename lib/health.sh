#!/bin/bash

# SYSTEM
check_system() {
    if [ -f /etc/os-release ]; then 
        source /etc/os-release
        OS_INFO="$NAME $(uname -m)"
    else
        OS_INFO="$(uname -s) $(uname -m)"
    fi

    KERNEL_INFO="$(uname) $(uname -r)"

    UPTIME="$(uptime -p | sed 's/up //' | cut -d',' -f1,2)"

    CURRENT_TIME=$(date "+%Y-%m-%d %H:%M:%S")

    printf "\nSystem\n"
    echo   "--------------------------------------------------"

    printf "Hostname        :   $HOSTNAME\n"
    printf "OS              :   $OS_INFO\n"
    printf "Kernel          :   $KERNEL_INFO\n"
    printf "Uptime          :   $UPTIME\n"
    printf "Current time    :   $CURRENT_TIME\n"
}

# CPU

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

check_cpu() {
    CPU_CORE=$(nproc)

    read LOAD_1m LOAD_5m LOAD_15m _ < /proc/loadavg

    CPU_USAGE=$(cpu_usage)

    CPU_STATUS=$(cpu_status)

    printf "\nCPU\n"
    echo   "--------------------------------------------------"

    printf "CPU cores       :   $CPU_CORE\n"
    printf "Load averange   :   $LOAD_1m $LOAD_5m $LOAD_15m\n"
    printf "CPU usage       :   %s\n" "$CPU_USAGE"
    printf "Status          :   $CPU_STATUS\n"

    return
}

# Mem
check_memory() {
    if [ -f /proc/meminfo ]; then
        MEM_TOTAL="$(cat /proc/meminfo | grep "MemTotal" | awk '{ printf $2 }' )"
        #MEM_TOTAL=$(( MEMTOTAL/1048576 ))
        MEM_TOTAL=$(echo "scale=2; $MEM_TOTAL / 1048576" | bc)

        MEM_AVAILABLE="$(cat /proc/meminfo | grep "MemAvailable" | awk '{ printf $2 }' )"
        #MEM_AVAILABLE=$(( MEM_AVAILABLE/1048576 ))
        MEM_AVAILABLE=$(echo "scale=2; $MEM_AVAILABLE / 1048675" | bc )

        #MEM_USED=$(( MEM_TOTAL-MEM_AVAILABLE ))
        MEM_USED=$( echo "scale=2; $MEM_TOTAL - $MEM_AVAILABLE" | bc )

        #MEM_USAGE=$(( MEM_USED*100/MEM_TOTAL ))
        MEM_USAGE=$( echo "scale=2; $MEM_USED * 100 / $MEM_TOTAL" | bc )

        # if (( $MEM_USAGE < $MEM_WARNING )); then
        #     MEM_STATUS="OK"
        # elif (( $MEM_USAGE < $MEM_CRITICAL )); then
        #     MEM_STATUS="WARNING"
        # else
        #     MEM_STATUS="CRITICAL"
        # fi

        if $(awk "BEGIN {exit !($MEM_USAGE < $MEM_WARNING)}"); then
            MEM_STATUS="OK"
        elif $(awk "BEGIN {exit !($MEM_USAGE < $MEM_CRITICAL)}"); then
            MEM_STATUS="WARNING"
        else
            MEM_STATUS="CRITICAL"
        fi
    else
        MEM_TOTAL="Unknown"
        MEM_AVAILABLE="Unknown"
        MEM_USED="Unknown"
        MEM_USAGE="Unknown"
        MEM_STATUS="Unknown"
    fi

    printf "\nMemory\n"
    echo   "--------------------------------------------------"

    printf "Mem total       :   %.2f\n" "$MEM_TOTAL"
    printf "Mem used        :   %.2f\n" "$MEM_USED"
    printf "Mem available   :   %.2f\n" "$MEM_AVAILABLE"
    printf "Usage           :   %.2f%%\n" "$MEM_USAGE"
    printf "Status          :   $MEM_STATUS\n"

    return
}

# Disk Usage check

check_disk() {
    printf "\nDisk\n"
    echo   "--------------------------------------------------"

    printf "Filesystem\tSize\tUsed\tAvail\tUse\tStatus\tMount\n"
    
    df -h | tail -n +2 | \
    while read -r fs size used avail use_pct mount; do
        # remove %, Ex: 85% -> 85
        pct="${use_pct%\%}"

        # In case pct is not a number
        [[ ! "$pct" =~ ^[0-9]+$ ]] && continue

        # Skip unimportant file system
        [[ ! "$fs" == "/dev/"* ]] && continue

        # check disk status
        if [ $pct -lt $DISK_WARNING ]; then
            status="OK"
        elif [ $pct -lt $DISK_CRITICAL ]; then
            status="WARINING"
        else
            status="CRITICAL"
        fi

        printf "%s\t%s\t%s\t%s\t%s\t%s\t%s\n" \
            "$fs" "$size" "$used" "$avail" "$use_pct" "$status" "$mount"
    done

    return
}

# Process

check_process() {
    # -e : lấy tất cả tiến trình
    # -o : chỉ định output, Ví dụ:
    # ps -o pid,state,args : đưa ra danh sách kèm pid, trạng thái và lệnh thực hiện
    PROC_TOTAL=$(ps -e --no-header | wc -l)
    
    #PROC_RUNNING_TOTAL=$(ps -ax -o pid,state,args | awk '$2 == "R"' | wc -l)
    #PROC_SLEEP_TOTAL=$(ps -ax -o pid,state,args | awk '$2 == "S"' | wc -l)
    #PROC_ZOMBIE_TOTAL=$(ps -ax -o pid,state,args | awk '$2 == "Z"' | wc -l)

    # Pipe 1 lần và read
    read PROC_RUNNING_TOTAL PROC_SLEEP_TOTAL PROC_ZOMBIE_TOTAL < <(
        ps -ax -o state= | 
        awk '
            $1 == "R" { r++ }
            $1 == "S" { s++ }
            $1 == "Z" { z++ }
            END { print r+0, s+0, z+0 }
        '
    )

    printf "\nProcess\n"
    echo   "--------------------------------------------------"

    printf "Tasks           : %d total, %d running, %d sleeping, %d zombie\n" \
        "$PROC_TOTAL" "$PROC_RUNNING_TOTAL" "$PROC_SLEEP_TOTAL" "$PROC_ZOMBIE_TOTAL"
    
    printf "Top CPU:\n"
    printf "  PID\tCommand\t\t\t   %%CPU\n"

    ps -eo pid,cmd,%cpu --sort=-%cpu --no-header | head -5

    printf "Top Memory:\n"
    printf "  PID\tCommand\t\t\t   %%MEM\n"

    ps -eo pid,cmd,%mem --sort=-%mem --no-header | head -5

    return
}

# Summary

health_check() {
    echo "=================================================="
    echo "             LINUX QUICK HEALTH CHECK             "
    echo "=================================================="

    check_system

    check_cpu

    check_memory

    check_disk

    check_process

    return
}
