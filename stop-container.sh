#!/bin/bash

PORT=10012
CONTAINER_NAME="user-management-${PORT}"
DEPLOY_DIR="/opt/app-${PORT}"
LOG_DIR="${DEPLOY_DIR}/logs"

echo "========================================"
echo " Stop Container Script"
echo " Port: ${PORT}"
echo "========================================"

echo "Stopping container ${CONTAINER_NAME}..."
docker stop ${CONTAINER_NAME} 2>/dev/null || echo "Container not running"

echo "Removing container ${CONTAINER_NAME}..."
docker rm ${CONTAINER_NAME} 2>/dev/null || echo "Container not found"

echo "========================================"
echo " Container stopped and removed!"
echo "========================================"
