#!/bin/bash

# Hardcore truoc
source "./lib/health.sh"
source "./lib/common.sh"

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