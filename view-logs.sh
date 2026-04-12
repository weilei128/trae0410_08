#!/bin/bash

PORT=10012
CONTAINER_NAME="user-management-${PORT}"
DEPLOY_DIR="/opt/app-${PORT}"
LOG_DIR="${DEPLOY_DIR}/logs"

echo "========================================"
echo " View Logs Script"
echo " Port: ${PORT}"
echo "========================================"

if [ "$1" = "-f" ] || [ "$1" = "--follow" ]; then
    echo "Following container logs (Ctrl+C to exit)..."
    docker logs -f ${CONTAINER_NAME}
elif [ "$1" = "-n" ]; then
    echo "Last $2 lines of container logs:"
    docker logs --tail $2 ${CONTAINER_NAME}
else
    echo "Recent container logs:"
    docker logs --tail 100 ${CONTAINER_NAME}
fi
