#!/bin/bash

set -e


APP_NAME="server-tool"
CONFIG_FILE_NAME="server-tool.conf"
INSTALL_DIR="/usr/local/bin"
CONFIG_DIR="/etc/server-tool"
LIB_DIR="/usr/local/lib/server-tool"
LOG_DIR="/var/log/server-tool"


echo "Uninstalling $APP_NAME..."


if (( $EUID != 0 )); then
    echo "Please run this script as root."
    echo "Example: sudo ./scripts/uninstall.sh"
    exit 1
fi


if [[ -f "$INSTALL_DIR/$APP_NAME" ]]; then
    rm -f "$INSTALL_DIR/$APP_NAME"
fi


if [[ -d "$CONFIG_DIR" ]]; then
    rm -rf "$CONFIG_DIR"
fi


if [[ -d "$LIB_DIR" ]]; then
    rm -rf "$LIB_DIR"
fi


if [[ -d "$LOG_DIR" ]]; then
    rm -rf "$LOG_DIR"
fi


echo "Uninstall complete!"