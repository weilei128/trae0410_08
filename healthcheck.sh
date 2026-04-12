#!/bin/sh
# ============================================
# 容器健康检查脚本 - 端口10013
# ============================================

# 检查Nginx是否运行
if ! pgrep -x "nginx" > /dev/null; then
    echo "Nginx not running"
    exit 1
fi

# 检查后端Java进程是否运行
if ! pgrep -f "java.*backend.jar" > /dev/null; then
    echo "Backend not running"
    exit 1
fi

# 检查端口监听
curl -sf http://localhost:10013/health > /dev/null 2>&1
if [ $? -ne 0 ]; then
    echo "Port 10013 not responding"
    exit 1
fi

# 检查后端API健康状态
curl -sf http://localhost:8080/actuator/health > /dev/null 2>&1
if [ $? -ne 0 ]; then
    # 如果actuator不存在，尝试根路径
    curl -sf http://localhost:8080/ > /dev/null 2>&1
    if [ $? -ne 0 ]; then
        echo "Backend API not responding"
        exit 1
    fi
fi

echo "Healthy"
exit 0
