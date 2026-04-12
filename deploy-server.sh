#!/bin/bash

PORT=10012
IMAGE_NAME="user-management-${PORT}"
CONTAINER_NAME="user-management-${PORT}"
DEPLOY_DIR="/opt/app-${PORT}"
DATA_DIR="${DEPLOY_DIR}/data"
LOG_DIR="${DEPLOY_DIR}/logs"

echo "========================================"
echo " Server Deploy Script"
echo " Port: ${PORT}"
echo "========================================"

echo "[1/5] Creating directories..."
mkdir -p ${DEPLOY_DIR}
mkdir -p ${DATA_DIR}
mkdir -p ${LOG_DIR}

echo "[2/5] Loading Docker image..."
docker load -i ${DEPLOY_DIR}/${IMAGE_NAME}.tar

echo "[3/5] Stopping and removing old container..."
docker stop ${CONTAINER_NAME} 2>/dev/null || true
docker rm ${CONTAINER_NAME} 2>/dev/null || true

echo "[4/5] Running new container..."
docker run -d \
    --name ${CONTAINER_NAME} \
    --network host \
    -e SERVER_PORT=${PORT} \
    -e DATA_DIR=${DATA_DIR} \
    -v ${DATA_DIR}:${DATA_DIR} \
    -v ${LOG_DIR}:/app/logs \
    --restart unless-stopped \
    ${IMAGE_NAME}:latest

echo "[5/5] Cleaning up tar file..."
rm -f ${DEPLOY_DIR}/${IMAGE_NAME}.tar

echo "========================================"
echo " Deploy completed successfully!"
echo " Container: ${CONTAINER_NAME}"
echo " Port: ${PORT}"
echo "========================================"

echo "Waiting for container to start..."
sleep 10

echo "Checking container health..."
docker ps --filter "name=${CONTAINER_NAME}" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

echo ""
echo "Health check:"
curl -s http://localhost:${PORT}/api/health || echo "Health check failed - container may still be starting"
