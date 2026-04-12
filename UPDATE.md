# DevOps部署方案 - 端口10013

## 项目结构
```
project/
├── frontend/           # Vue前端项目
├── backend/            # SpringBoot后端项目
├── Dockerfile          # 单容器部署配置
├── nginx-10013.conf    # Nginx配置
├── healthcheck.sh      # 健康检查脚本
├── start.sh            # 容器启动脚本
├── deploy-local.sh     # 本地打包上传脚本
├── deploy-server.sh    # 服务器构建脚本
└── manage-10013.sh     # 容器管理脚本
```

## 首次部署步骤

### 1. 本地打包上传
```bash
# 赋予执行权限
chmod +x deploy-local.sh

# 执行打包上传
./deploy-local.sh
```

### 2. 服务器端构建运行
```bash
# SSH登录服务器
ssh -i ~/.ssh/id_rsa root@49.235.161.106

# 进入部署目录
cd /opt/deploy-10013

# 赋予执行权限
chmod +x deploy-server.sh manage-10013.sh

# 执行部署
./deploy-server.sh
```

## 更新步骤

### 方式一: 完整重新部署
```bash
# 1. 本地执行打包上传
./deploy-local.sh

# 2. SSH登录服务器执行更新
ssh -i ~/.ssh/id_rsa root@49.235.161.106 "cd /opt/deploy-10013 && ./deploy-server.sh"
```

### 方式二: 仅更新代码(保留数据)
```bash
# 1. 停止旧容器
ssh -i ~/.ssh/id_rsa root@49.235.161.106 "cd /opt/deploy-10013 && ./manage-10013.sh stop"

# 2. 本地重新打包上传
./deploy-local.sh

# 3. 服务器重新构建运行
ssh -i ~/.ssh/id_rsa root@49.235.161.106 "cd /opt/deploy-10013 && ./deploy-server.sh"
```

## 管理命令

### 停止容器
```bash
./manage-10013.sh stop
```

### 查看日志
```bash
# 容器日志
./manage-10013.sh logs

# 后端日志
./manage-10013.sh backend

# Nginx日志
./manage-10013.sh nginx
```

### 查看状态
```bash
./manage-10013.sh status
```

### 健康检查
```bash
./manage-10013.sh health
```

### 重启容器
```bash
./manage-10013.sh restart
```

### 进入容器Shell
```bash
./manage-10013.sh shell
```

## 测试验证

### 1. 前端测试
```bash
# 访问前端页面
curl http://49.235.161.106:10013/
```

### 2. 后端API测试
```bash
# 测试后端API
curl http://49.235.161.106:10013/api/
```

### 3. 健康检查端点
```bash
# 容器健康检查
curl http://49.235.161.106:10013/health
```

## 目录说明

| 目录 | 说明 |
|------|------|
| `/opt/deploy-10013` | 部署文件目录 |
| `/opt/data-10013` | 数据持久化目录(宿主机挂载) |
| `/opt/logs-10013` | 日志目录(宿主机挂载) |

## 端口说明

| 端口 | 用途 |
|------|------|
| 10013 | 对外服务端口(Nginx) |
| 8080 | 内部后端端口(容器内) |

## 注意事项

1. **100%隔离**: 本方案仅操作端口10013资源，不影响10011/10012
2. **数据持久化**: 数据存储在 `/opt/data-10013`
3. **日志留存**: 日志存储在 `/opt/logs-10013`
4. **健康检查**: 自动每30秒检查一次容器健康状态
