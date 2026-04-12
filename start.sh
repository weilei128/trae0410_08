#!/bin/sh
# ============================================
# 容器启动脚本 - 端口10013
# 确保前后端都启动并保持运行
# ============================================

echo "=========================================="
echo "Starting Application - Port $PORT"
echo "=========================================="

# 启动Nginx
echo "[1/2] Starting Nginx..."
nginx

# 等待Nginx启动
sleep 2

# 检查Nginx是否成功启动
if ! pgrep -x "nginx" > /dev/null; then
    echo "ERROR: Nginx failed to start"
    exit 1
fi
echo "Nginx started successfully"

# 启动后端Java应用
echo "[2/2] Starting Backend Java Application..."
nohup java -jar \
    -Dserver.port=8080 \
    -Dlogging.file.path=/app/logs \
    -Dspring.profiles.active=prod \
    /app/backend.jar > /app/logs/backend.log 2>&1 &

JAVA_PID=$!
echo "Java PID: $JAVA_PID"

# 等待后端启动
sleep 10

# 检查Java进程是否成功启动
if ! kill -0 $JAVA_PID 2>/dev/null; then
    echo "ERROR: Backend failed to start"
    cat /app/logs/backend.log
    exit 1
fi

# 检查后端端口是否监听
echo "Checking backend port 8080..."
for i in 1 2 3 4 5; do
    if netstat -tlnp 2>/dev/null | grep -q ":8080"; then
        echo "Backend port 8080 is listening"
        break
    fi
    if [ $i -eq 5 ]; then
        echo "WARNING: Backend port 8080 not detected, but process is running"
    fi
    sleep 2
done

echo "Backend started successfully"

echo "=========================================="
echo "Application Started Successfully!"
echo "Port: $PORT"
echo "Nginx: Running"
echo "Backend: Running (PID: $JAVA_PID)"
echo "=========================================="

# 保持容器运行 - 监控进程
while true; do
    # 检查Nginx
    if ! pgrep -x "nginx" > /dev/null; then
        echo "ERROR: Nginx stopped unexpectedly"
        exit 1
    fi

    # 检查Java后端
    if ! kill -0 $JAVA_PID 2>/dev/null; then
        echo "ERROR: Backend stopped unexpectedly"
        exit 1
    fi

    sleep 10
done
