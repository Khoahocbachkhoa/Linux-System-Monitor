#!/bin/bash

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

CONFIG_FILE="$PROJECT_DIR/config/server-tool.conf"

source "$CONFIG_FILE"
source "$PROJECT_DIR/lib/health.sh"
source "$PROJECT_DIR/lib/common.sh"

case "$1" in
    "health")
        health_check
        ;;
    "backup")
        echo "backup"
        ;;
    "logs")
        echo "logs"
        ;;
    "service")
        echo "service"
        ;;
    "user")
        echo "user"
        ;;
    *)
        echo "none"
        ;;
esac