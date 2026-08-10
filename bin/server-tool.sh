#!/bin/bash

APP_NAME="server-tool"
CONFIG_FILE_NAME="server-tool.conf"
INSTALL_DIR="/usr/local/bin"
CONFIG_DIR="/etc/server-tool"
LIB_DIR="/usr/local/lib/server-tool"
LOG_DIR="/var/log/server-tool"

source "$CONFIG_DIR/$CONFIG_FILE_NAME"
source "$LIB_DIR/network.sh"
source "$LIB_DIR/process.sh"
source "$LIB_DIR/services.sh"
source "$LIB_DIR/system.sh"

# echo "=================================================="
# echo "             LINUX QUICK HEALTH CHECK             "
# echo "=================================================="

while [[ $# -gt 0 ]]; do
    case "$1" in
        -h | --help)
            echo "server-tool [-h] [-p] [--cpu] [--sys] [--memory] [--disk-usage] [--services] [--proc] [--net] [--all]"
            ;;

        -p)
            sudo cat "$CONFIG_DIR/$CONFIG_FILE_NAME"
            ;;

        --cpu)
            check_cpu
            ;;

        --sys)
            check_system
            ;;

        --memory)
            check_memory
            ;;

        --disk-usage)
            check_disk
            ;;

        --services)
            check_service
            check_required_service
            ;;

        --proc)
            check_process
            ;;

        --net)
            check_network
            ;;

        --all)
            check_system
            check_cpu
            check_memory
            check_disk
            check_process
            check_service
            check_required_service
            check_network
            ;;
    esac

    shift
done