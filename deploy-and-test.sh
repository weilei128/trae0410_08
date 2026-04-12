#!/bin/bash
# ============================================
# 一键部署并测试脚本 - 端口10013
# ============================================

set -e

SERVER_IP="49.235.161.106"
SERVER_USER="root"
PORT="10013"
SSH_KEY="~/.ssh/id_rsa"
REMOTE_DIR="/opt/deploy-${PORT}"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${GREEN}==========================================${NC}"
echo -e "${GREEN}一键部署并测试 - Port ${PORT}${NC}"
echo -e "${GREEN}==========================================${NC}"
echo ""

# 步骤1: 本地构建
echo -e "${BLUE}[步骤 1/6] 本地构建前端...${NC}"
cd frontend
npm install
npm run build
cd ..

echo -e "${BLUE}[步骤 2/6] 本地构建后端...${NC}"
cd backend
mvn clean package -DskipTests
cd ..

# 步骤2: 打包上传
echo -e "${BLUE}[步骤 3/6] 打包并上传...${NC}"
mkdir -p deploy-${PORT}
cp -r frontend deploy-${PORT}/
cp -r backend deploy-${PORT}/
cp Dockerfile deploy-${PORT}/
cp nginx-${PORT}.conf deploy-${PORT}/
cp healthcheck.sh deploy-${PORT}/
cp start.sh deploy-${PORT}/
cp test-deployment.sh deploy-${PORT}/
cp manage-${PORT}.sh deploy-${PORT}/

tar -czf deploy-${PORT}.tar.gz deploy-${PORT}/

ssh -i ${SSH_KEY} ${SERVER_USER}@${SERVER_IP} "mkdir -p ${REMOTE_DIR}"
scp -i ${SSH_KEY} deploy-${PORT}.tar.gz ${SERVER_USER}@${SERVER_IP}:${REMOTE_DIR}/

rm -rf deploy-${PORT}/
rm -f deploy-${PORT}.tar.gz

echo -e "${GREEN}上传完成!${NC}"
echo ""

# 步骤3: 服务器端部署
echo -e "${BLUE}[步骤 4/6] 服务器端解压...${NC}"
ssh -i ${SSH_KEY} ${SERVER_USER}@${SERVER_IP} << EOF
    cd ${REMOTE_DIR}
    tar -xzf deploy-${PORT}.tar.gz
    mv deploy-${PORT}/* .
    rm -rf deploy-${PORT}/
    rm -f deploy-${PORT}.tar.gz
    chmod +x *.sh
EOF

echo -e "${BLUE}[步骤 5/6] 服务器端构建并启动...${NC}"
ssh -i ${SSH_KEY} ${SERVER_USER}@${SERVER_IP} "cd ${REMOTE_DIR} && ./deploy-server.sh"

echo ""
echo -e "${GREEN}部署完成，等待服务启动...${NC}"
echo ""

# 步骤4: 测试验证
echo -e "${BLUE}[步骤 6/6] 运行测试验证...${NC}"
ssh -i ${SSH_KEY} ${SERVER_USER}@${SERVER_IP} "cd ${REMOTE_DIR} && ./test-deployment.sh"

echo ""
echo -e "${GREEN}==========================================${NC}"
echo -e "${GREEN}部署测试流程完成!${NC}"
echo -e "${GREEN}==========================================${NC}"
