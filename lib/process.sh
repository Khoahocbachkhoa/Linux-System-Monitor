#!/bin/bash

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