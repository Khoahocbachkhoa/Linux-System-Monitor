#!/bin/bash

set -e

APP_NAME="server-tool"
CONFIG_FILE_NAME="server-tool.conf"
INSTALL_DIR="/usr/local/bin"
CONFIG_DIR="/etc/server-tool"
LIB_DIR="/usr/local/lib/server-tool"
LOG_DIR="/var/log/server-tool"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCE_FILE="$SCRIPT_DIR/bin/server-tool.sh"
CONFIG_FILE="$SCRIPT_DIR/config/server-tool.conf"

echo "Installing $APP_NAME..."

if (( $EUID != 0 )); then
    echo "Please run this script as root."
    echo "Example: sudo ./scripts/install.sh"
    exit 1
fi

install -m 755 "$SOURCE_FILE" "$INSTALL_DIR/$APP_NAME"

mkdir -p "$CONFIG_DIR"

install -m 644 "$CONFIG_FILE" "$CONFIG_DIR/$CONFIG_FILE_NAME"

mkdir -p "$LOG_DIR"
chown "$USER":"$USER" $LOG_DIR

mkdir -p "$LIB_DIR"
cp -a "$SCRIPT_DIR/lib/." "$LIB_DIR/"

echo "Complete!..."