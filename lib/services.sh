#!/bin/bash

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