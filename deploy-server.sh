#!/bin/bash
# ============================================
# 服务器端构建/运行脚本 - 端口10013
# 服务器: 49.235.161.106
# ============================================

set -e

# 配置
PORT="10013"
APP_NAME="app-${PORT}"
IMAGE_NAME="image-${PORT}"
CONTAINER_NAME="container-${PORT}"
DEPLOY_DIR="/opt/deploy-${PORT}"
DATA_DIR="/opt/data-${PORT}"
LOGS_DIR="/opt/logs-${PORT}"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}==========================================${NC}"
echo -e "${GREEN}服务器部署 - Port ${PORT}${NC}"
echo -e "${GREEN}==========================================${NC}"

# 1. 解压部署包
echo -e "${YELLOW}[1/6] 解压部署包...${NC}"
cd ${DEPLOY_DIR}
if [ -f "deploy-${PORT}.tar.gz" ]; then
    tar -xzf deploy-${PORT}.tar.gz
    mv deploy-${PORT}/* .
    rm -rf deploy-${PORT}/
    rm -f deploy-${PORT}.tar.gz
fi

# 2. 创建持久化目录
echo -e "${YELLOW}[2/6] 创建持久化目录...${NC}"
mkdir -p ${DATA_DIR}
mkdir -p ${LOGS_DIR}

# 3. 清理旧容器和镜像
echo -e "${YELLOW}[3/6] 清理旧资源...${NC}"
# 停止并删除旧容器
if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
    echo "停止旧容器: ${CONTAINER_NAME}"
    docker stop ${CONTAINER_NAME} 2>/dev/null || true
    docker rm ${CONTAINER_NAME} 2>/dev/null || true
fi

# 删除旧镜像
if docker images --format '{{.Repository}}:{{.Tag}}' | grep -q "^${IMAGE_NAME}:latest$"; then
    echo "删除旧镜像: ${IMAGE_NAME}"
    docker rmi ${IMAGE_NAME}:latest 2>/dev/null || true
fi

# 清理悬空镜像
docker image prune -f 2>/dev/null || true

# 4. 构建新镜像
echo -e "${YELLOW}[4/6] 构建Docker镜像...${NC}"
docker build -t ${IMAGE_NAME}:latest .

# 5. 运行新容器
echo -e "${YELLOW}[5/6] 启动容器...${NC}"
docker run -d \
    --name ${CONTAINER_NAME} \
    --restart unless-stopped \
    -p ${PORT}:10013 \
    -v ${DATA_DIR}:/app/data \
    -v ${LOGS_DIR}:/app/logs \
    -v ${LOGS_DIR}/nginx:/var/log/nginx \
    -e PORT=${PORT} \
    -e APP_NAME=${APP_NAME} \
    --health-cmd="/app/healthcheck.sh" \
    --health-interval=30s \
    --health-timeout=10s \
    --health-start-period=60s \
    --health-retries=3 \
    ${IMAGE_NAME}:latest

# 6. 等待并检查状态
echo -e "${YELLOW}[6/6] 检查容器状态...${NC}"
sleep 10

if docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
    echo -e "${GREEN}容器运行成功!${NC}"
    docker ps --filter "name=${CONTAINER_NAME}"
else
    echo -e "${RED}容器启动失败!${NC}"
    docker logs ${CONTAINER_NAME} 2>/dev/null || true
    exit 1
fi

echo -e "${GREEN}==========================================${NC}"
echo -e "${GREEN}部署完成!${NC}"
echo -e "${GREEN}访问地址: http://49.235.161.106:${PORT}${NC}"
echo -e "${GREEN}日志目录: ${LOGS_DIR}${NC}"
echo -e "${GREEN}数据目录: ${DATA_DIR}${NC}"
echo -e "${GREEN}==========================================${NC}"
