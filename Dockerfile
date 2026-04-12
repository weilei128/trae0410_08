# ============================================
# SpringBoot + Vue 前后端分离单容器部署
# 端口: 10013
# ============================================

# 阶段1: 构建前端
FROM node:18-alpine AS frontend-builder

WORKDIR /app/frontend

# 复制前端源码
COPY frontend/package*.json ./
RUN npm install

COPY frontend/ ./
RUN npm run build

# ============================================
# 阶段2: 构建后端
FROM maven:3.9-eclipse-temurin-17-alpine AS backend-builder

WORKDIR /app/backend

# 复制后端源码
COPY backend/pom.xml ./
COPY backend/src ./src

# 构建JAR包
RUN mvn clean package -DskipTests

# ============================================
# 阶段3: 运行环境
FROM eclipse-temurin:17-jre-alpine

# 端口标识
ENV PORT=10013
ENV APP_NAME=app-10013

# 安装Nginx和必要的工具
RUN apk add --no-cache nginx curl

# 创建工作目录
WORKDIR /app

# 复制后端JAR
COPY --from=backend-builder /app/backend/target/*.jar /app/backend.jar

# 复制前端dist到Nginx目录
COPY --from=frontend-builder /app/frontend/dist /usr/share/nginx/html

# 复制Nginx配置
COPY nginx-10013.conf /etc/nginx/nginx.conf

# 创建日志和数据目录
RUN mkdir -p /app/logs /app/data

# 健康检查脚本
COPY healthcheck.sh /app/healthcheck.sh
RUN chmod +x /app/healthcheck.sh

# 启动脚本
COPY start.sh /app/start.sh
RUN chmod +x /app/start.sh

# 暴露端口
EXPOSE 10013

# 健康检查配置
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD /app/healthcheck.sh

# 启动命令
CMD ["/app/start.sh"]
