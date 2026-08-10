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
            status="WARNING"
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

    ps -eo pid,cmd,%cpu --sort=-%cpu --no-header | head -n "$PROC_NUM"

    printf "Top Memory:\n"
    printf "  PID\tCommand\t\t\t   %%MEM\n"

    ps -eo pid,cmd,%mem --sort=-%mem --no-header | head -n "$PROC_NUM"

    return
}

# Service

check_required_service() {
    printf "\nRequired Services\n"
    echo   "--------------------------------------------------"

    local required=0
    local installed=0
    local running=0
    local failed=0
    local disabled=0

    printf "%-20s %-12s %-12s %-10s\n" \
        "Service" "Status" "Enabled" "PID"

    for service in "${REQUIRED_SERVICES[@]}"; do
        ((required++))

        # Check service exists
        if ! systemctl cat "$service.service" &>/dev/null; then
            printf "%-20s %-12s %-12s %-10s\n" \
                "$service" "MISSING" "-" "-"
            continue
        fi

        ((installed++))

        # Active state
        state=$(systemctl show "$service.service" \
            --property=ActiveState \
            --value)

        # Enabled state
        enabled=$(systemctl is-enabled "$service.service" 2>/dev/null)

        # Main PID
        pid=$(systemctl show "$service.service" \
            --property=MainPID \
            --value)

        case "$state" in
            active)
                status="RUNNING"
                ((running++))
                ;;

            failed)
                status="FAILED"
                ((failed++))
                ;;

            *)
                status=$(printf '%s' "$state" | tr '[:lower:]' '[:upper:]')
                ;;
        esac

        if [[ "$enabled" != "enabled" ]]; then
            ((disabled++))
        fi

        # PID 0 means no process
        [[ "$pid" == "0" ]] && pid="-"

        printf "%-20s %-12s %-12s %-10s\n" \
            "$service" "$status" "$enabled" "$pid"
    done

    echo

    printf "Required        : %d\n" "$required"
    printf "Installed       : %d\n" "$installed"
    printf "Running         : %d\n" "$running"
    printf "Failed          : %d\n" "$failed"
    printf "Disabled        : %d\n" "$disabled"

    return
}

check_service() {
    printf "\nService Overview\n"
    echo   "--------------------------------------------------"

    if ! command -v systemctl &>/dev/null; then
        echo "systemd             : Not available"
        return 1
    fi

    local total running failed inactive enabled

    total=$(systemctl list-units \
        --type=service \
        --all \
        --no-legend \
        --no-pager | wc -l)

    running=$(systemctl list-units \
        --type=service \
        --state=running \
        --no-legend \
        --no-pager | wc -l)

    failed=$(systemctl list-units \
        --type=service \
        --state=failed \
        --no-legend \
        --no-pager | wc -l)

    inactive=$(systemctl list-units \
        --type=service \
        --state=inactive \
        --no-legend \
        --no-pager | wc -l)

    enabled=$(systemctl list-unit-files \
        --type=service \
        --state=enabled \
        --no-legend \
        --no-pager | wc -l)

    printf "Total           : %d\n" "$total"
    printf "Running         : %d\n" "$running"
    printf "Inactive        : %d\n" "$inactive"
    printf "Failed          : %d\n" "$failed"
    printf "Enabled         : %d\n" "$enabled"

    if (( failed == 0 )); then
        printf "Health          : OK\n"
    else
        printf "\nFailed services:\n"

        systemctl list-units \
            --type=service \
            --state=failed \
            --no-legend \
            --no-pager |
            awk '{printf "  %-35s %s\n", $1, $4}'
    fi

    return 0
}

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

    check_service

    check_required_service

    check_network

    return
}
