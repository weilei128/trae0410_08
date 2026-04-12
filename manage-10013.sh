#!/bin/bash
# ============================================
# 容器管理脚本 - 端口10013
# 功能: 停止/日志/状态/重启
# ============================================

set -e

# 配置
PORT="10013"
CONTAINER_NAME="container-${PORT}"
IMAGE_NAME="image-${PORT}"
LOGS_DIR="/opt/logs-${PORT}"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 显示帮助
show_help() {
    echo -e "${GREEN}==========================================${NC}"
    echo -e "${GREEN}容器管理脚本 - Port ${PORT}${NC}"
    echo -e "${GREEN}==========================================${NC}"
    echo ""
    echo "用法: $0 [命令]"
    echo ""
    echo "命令:"
    echo "  stop       停止并删除容器"
    echo "  logs       查看容器日志"
    echo "  status     查看容器状态"
    echo "  restart    重启容器"
    echo "  shell      进入容器Shell"
    echo "  clean      清理所有资源(容器+镜像+数据)"
    echo "  health     健康检查"
    echo "  backend    查看后端日志"
    echo "  nginx      查看Nginx日志"
    echo ""
}

# 停止容器
stop_container() {
    echo -e "${YELLOW}停止容器: ${CONTAINER_NAME}${NC}"
    if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
        docker stop ${CONTAINER_NAME} 2>/dev/null || true
        docker rm ${CONTAINER_NAME} 2>/dev/null || true
        echo -e "${GREEN}容器已停止并删除${NC}"
    else
        echo -e "${RED}容器不存在${NC}"
    fi
}

# 查看日志
view_logs() {
    echo -e "${YELLOW}查看容器日志...${NC}"
    if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
        docker logs -f --tail=100 ${CONTAINER_NAME}
    else
        echo -e "${RED}容器不存在${NC}"
    fi
}

# 查看状态
view_status() {
    echo -e "${YELLOW}容器状态:${NC}"
    docker ps --filter "name=${CONTAINER_NAME}" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
    echo ""
    echo -e "${YELLOW}健康检查状态:${NC}"
    docker inspect --format='{{.State.Health.Status}}' ${CONTAINER_NAME} 2>/dev/null || echo "N/A"
}

# 重启容器
restart_container() {
    echo -e "${YELLOW}重启容器: ${CONTAINER_NAME}${NC}"
    if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
        docker restart ${CONTAINER_NAME}
        echo -e "${GREEN}容器已重启${NC}"
    else
        echo -e "${RED}容器不存在${NC}"
    fi
}

# 进入容器Shell
enter_shell() {
    echo -e "${YELLOW}进入容器Shell...${NC}"
    if docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
        docker exec -it ${CONTAINER_NAME} /bin/sh
    else
        echo -e "${RED}容器未运行${NC}"
    fi
}

# 清理所有资源
clean_all() {
    echo -e "${RED}警告: 这将删除所有相关资源!${NC}"
    read -p "确认继续? (y/N): " confirm
    if [[ $confirm == [yY] || $confirm == [yY][eE][sS] ]]; then
        echo -e "${YELLOW}清理资源...${NC}"
        docker stop ${CONTAINER_NAME} 2>/dev/null || true
        docker rm ${CONTAINER_NAME} 2>/dev/null || true
        docker rmi ${IMAGE_NAME}:latest 2>/dev/null || true
        echo -e "${GREEN}清理完成${NC}"
    else
        echo "已取消"
    fi
}

# 健康检查
health_check() {
    echo -e "${YELLOW}健康检查:${NC}"
    docker exec ${CONTAINER_NAME} /app/healthcheck.sh 2>/dev/null || echo "Health check failed"
    echo ""
    echo -e "${YELLOW}容器健康状态:${NC}"
    docker inspect --format='{{.State.Health.Status}}' ${CONTAINER_NAME} 2>/dev/null || echo "N/A"
}

# 查看后端日志
view_backend_logs() {
    echo -e "${YELLOW}后端日志:${NC}"
    if [ -f "${LOGS_DIR}/backend.log" ]; then
        tail -f ${LOGS_DIR}/backend.log
    else
        docker exec ${CONTAINER_NAME} tail -f /app/logs/backend.log 2>/dev/null || echo "无法读取日志"
    fi
}

# 查看Nginx日志
view_nginx_logs() {
    echo -e "${YELLOW}Nginx访问日志:${NC}"
    if [ -f "${LOGS_DIR}/nginx/access.log" ]; then
        tail -f ${LOGS_DIR}/nginx/access.log
    else
        docker exec ${CONTAINER_NAME} tail -f /var/log/nginx/access.log 2>/dev/null || echo "无法读取日志"
    fi
}

# 主逻辑
case "${1:-}" in
    stop)
        stop_container
        ;;
    logs)
        view_logs
        ;;
    status)
        view_status
        ;;
    restart)
        restart_container
        ;;
    shell)
        enter_shell
        ;;
    clean)
        clean_all
        ;;
    health)
        health_check
        ;;
    backend)
        view_backend_logs
        ;;
    nginx)
        view_nginx_logs
        ;;
    *)
        show_help
        ;;
esac
