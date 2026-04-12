# 健康检查配置 - 端口10013

## 1. Dockerfile 健康检查配置

```dockerfile
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD /app/healthcheck.sh
```

### 参数说明
| 参数 | 值 | 说明 |
|------|-----|------|
| interval | 30s | 检查间隔时间 |
| timeout | 10s | 检查超时时间 |
| start-period | 60s | 启动宽限期 |
| retries | 3 | 失败重试次数 |

## 2. 健康检查脚本 (healthcheck.sh)

```bash
#!/bin/sh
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
    curl -sf http://localhost:8080/ > /dev/null 2>&1
    if [ $? -ne 0 ]; then
        echo "Backend API not responding"
        exit 1
    fi
fi

echo "Healthy"
exit 0
```

## 3. 检查项说明

| 检查项 | 说明 |
|--------|------|
| Nginx进程 | 确保前端服务运行 |
| Java进程 | 确保后端服务运行 |
| 端口10013 | 确保Nginx监听端口 |
| 后端API | 确保后端API可访问 |

## 4. 查看健康状态命令

```bash
# 查看容器健康状态
docker inspect --format='{{.State.Health.Status}}' container-10013

# 查看健康检查日志
docker inspect --format='{{json .State.Health}}' container-10013 | jq

# 手动执行健康检查
docker exec container-10013 /app/healthcheck.sh
```

## 5. 健康状态值

| 状态 | 说明 |
|------|------|
| starting | 启动中(在start-period内) |
| healthy | 健康 |
| unhealthy | 不健康(连续retries次失败) |

## 6. Nginx健康检查端点

```nginx
location /health {
    access_log off;
    return 200 "healthy\n";
    add_header Content-Type text/plain;
}
```

## 7. 外部健康检查

```bash
# 测试容器健康端点
curl http://49.235.161.106:10013/health

# 测试前端页面
curl -I http://49.235.161.106:10013/

# 测试后端API
curl http://49.235.161.106:10013/api/
```
