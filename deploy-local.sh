#!/bin/bash
# ============================================
# 本地打包上传脚本 - 端口10013
# 服务器: 49.235.161.106
# ============================================

set -e

# 配置
SERVER_IP="49.235.161.106"
SERVER_USER="root"
PORT="10013"
REMOTE_DIR="/opt/deploy-${PORT}"
SSH_KEY="~/.ssh/id_rsa"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}==========================================${NC}"
echo -e "${GREEN}本地打包上传 - Port ${PORT}${NC}"
echo -e "${GREEN}==========================================${NC}"

# 1. 本地构建前端
echo -e "${YELLOW}[1/5] 构建前端...${NC}"
cd frontend
npm install
npm run build
cd ..

# 2. 本地构建后端
echo -e "${YELLOW}[2/5] 构建后端...${NC}"
cd backend
mvn clean package -DskipTests
cd ..

# 3. 创建部署包目录
echo -e "${YELLOW}[3/5] 创建部署包...${NC}"
mkdir -p deploy-${PORT}
cp -r frontend deploy-${PORT}/
cp -r backend deploy-${PORT}/
cp Dockerfile deploy-${PORT}/
cp nginx-${PORT}.conf deploy-${PORT}/
cp healthcheck.sh deploy-${PORT}/
cp start.sh deploy-${PORT}/

# 4. 打包
echo -e "${YELLOW}[4/5] 打包文件...${NC}"
tar -czf deploy-${PORT}.tar.gz deploy-${PORT}/

# 5. 上传到服务器
echo -e "${YELLOW}[5/5] 上传到服务器...${NC}"
ssh -i ${SSH_KEY} ${SERVER_USER}@${SERVER_IP} "mkdir -p ${REMOTE_DIR}"
scp -i ${SSH_KEY} deploy-${PORT}.tar.gz ${SERVER_USER}@${SERVER_IP}:${REMOTE_DIR}/

# 清理本地临时文件
rm -rf deploy-${PORT}/
rm -f deploy-${PORT}.tar.gz

echo -e "${GREEN}==========================================${NC}"
echo -e "${GREEN}上传完成!${NC}"
echo -e "${GREEN}远程目录: ${REMOTE_DIR}${NC}"
echo -e "${GREEN}==========================================${NC}"
