#!/bin/bash

PORT=10012
CONTAINER_NAME="user-management-${PORT}"

echo "========================================"
echo " Health Check Script"
echo " Port: ${PORT}"
echo "========================================"

echo "Container Status:"
docker ps --filter "name=${CONTAINER_NAME}" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

echo ""
echo "Docker Health Status:"
docker inspect --format='{{.State.Health.Status}}' ${CONTAINER_NAME} 2>/dev/null || echo "Container not found or health check not configured"

echo ""
echo "Health Endpoint Check:"
curl -s http://localhost:${PORT}/api/health | python3 -m json.tool 2>/dev/null || curl -s http://localhost:${PORT}/api/health || echo "Health endpoint not responding"

echo ""
echo "Frontend Check:"
curl -s -o /dev/null -w "HTTP Status: %{http_code}\n" http://localhost:${PORT}/

echo ""
echo "API Check:"
curl -s -o /dev/null -w "HTTP Status: %{http_code}\n" http://localhost:${PORT}/api/users
