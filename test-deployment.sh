#!/bin/bash
# ============================================
# 部署测试验证脚本 - 端口10013
# ============================================

set -e

SERVER_IP="49.235.161.106"
PORT="10013"
BASE_URL="http://${SERVER_IP}:${PORT}"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}==========================================${NC}"
echo -e "${GREEN}部署测试验证 - Port ${PORT}${NC}"
echo -e "${GREEN}==========================================${NC}"

TEST_PASSED=0
TEST_FAILED=0

# 测试函数
test_endpoint() {
    local name=$1
    local url=$2
    local expected_code=${3:-200}
    
    echo -e "${YELLOW}测试: ${name}${NC}"
    echo "  URL: ${url}"
    
    HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "${url}" 2>/dev/null || echo "000")
    
    if [ "$HTTP_CODE" = "$expected_code" ]; then
        echo -e "  ${GREEN}✓ 通过 (HTTP ${HTTP_CODE})${NC}"
        ((TEST_PASSED++))
    else
        echo -e "  ${RED}✗ 失败 (期望 ${expected_code}, 实际 ${HTTP_CODE})${NC}"
        ((TEST_FAILED++))
    fi
    echo ""
}

# 等待服务启动
echo -e "${YELLOW}等待服务启动 (10秒)...${NC}"
sleep 10

echo -e "${GREEN}==========================================${NC}"
echo -e "${GREEN}开始测试${NC}"
echo -e "${GREEN}==========================================${NC}"
echo ""

# 1. 测试Nginx健康检查端点
test_endpoint "Nginx健康检查" "${BASE_URL}/health" "200"

# 2. 测试前端页面
test_endpoint "前端首页" "${BASE_URL}/" "200"

# 3. 测试前端静态资源
test_endpoint "前端JS资源" "${BASE_URL}/index.html" "200"

# 4. 测试后端API
test_endpoint "后端API根路径" "${BASE_URL}/api/" "200"

# 5. 测试后端Actuator健康检查
test_endpoint "后端Actuator健康" "${BASE_URL}/api/actuator/health" "200"

# 6. 测试容器健康状态
echo -e "${YELLOW}测试: Docker容器健康状态${NC}"
HEALTH_STATUS=$(docker inspect --format='{{.State.Health.Status}}' container-${PORT} 2>/dev/null || echo "unknown")
if [ "$HEALTH_STATUS" = "healthy" ]; then
    echo -e "  ${GREEN}✓ 通过 (状态: ${HEALTH_STATUS})${NC}"
    ((TEST_PASSED++))
else
    echo -e "  ${RED}✗ 失败 (状态: ${HEALTH_STATUS})${NC}"
    ((TEST_FAILED++))
fi
echo ""

# 7. 测试进程状态
echo -e "${YELLOW}测试: 容器内进程状态${NC}"
NGINX_RUNNING=$(docker exec container-${PORT} pgrep -x "nginx" 2>/dev/null | wc -l)
JAVA_RUNNING=$(docker exec container-${PORT} pgrep -f "java.*backend.jar" 2>/dev/null | wc -l)

if [ "$NGINX_RUNNING" -gt 0 ]; then
    echo -e "  ${GREEN}✓ Nginx运行中 (进程数: ${NGINX_RUNNING})${NC}"
    ((TEST_PASSED++))
else
    echo -e "  ${RED}✗ Nginx未运行${NC}"
    ((TEST_FAILED++))
fi

if [ "$JAVA_RUNNING" -gt 0 ]; then
    echo -e "  ${GREEN}✓ Java后端运行中 (进程数: ${JAVA_RUNNING})${NC}"
    ((TEST_PASSED++))
else
    echo -e "  ${RED}✗ Java后端未运行${NC}"
    ((TEST_FAILED++))
fi
echo ""

# 测试总结
echo -e "${GREEN}==========================================${NC}"
echo -e "${GREEN}测试总结${NC}"
echo -e "${GREEN}==========================================${NC}"
echo -e "通过: ${GREEN}${TEST_PASSED}${NC}"
echo -e "失败: ${RED}${TEST_FAILED}${NC}"
echo ""

if [ "$TEST_FAILED" -eq 0 ]; then
    echo -e "${GREEN}所有测试通过! 部署成功!${NC}"
    echo -e "${GREEN}访问地址: ${BASE_URL}${NC}"
    exit 0
else
    echo -e "${RED}部分测试失败，请检查日志:${NC}"
    echo "  容器日志: docker logs container-${PORT}"
    echo "  后端日志: docker exec container-${PORT} tail /app/logs/backend.log"
    exit 1
fi
