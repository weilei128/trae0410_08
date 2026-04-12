FROM maven:3.8-openjdk-8 AS backend-build
WORKDIR /app
COPY backend/pom.xml .
RUN mvn dependency:go-offline -B
COPY backend/src ./src
RUN mvn clean package -DskipTests

FROM node:18-alpine AS frontend-build
WORKDIR /app
COPY frontend/package*.json ./
RUN npm install
COPY frontend .
RUN npm run build

FROM openjdk:8-jdk-alpine
WORKDIR /app

RUN apk add --no-cache nginx supervisor curl tzdata && \
    cp /usr/share/zoneinfo/Asia/Shanghai /etc/localtime && \
    echo "Asia/Shanghai" > /etc/timezone

COPY --from=backend-build /app/target/*.jar /app/backend-10011.jar
COPY --from=frontend-build /app/dist /usr/share/nginx/html-10011
COPY nginx-10011.conf /etc/nginx/conf.d/default.conf
COPY supervisord-10011.conf /etc/supervisord.conf

RUN mkdir -p /app/data-10011 /app/logs-10011 && \
    chmod 755 /app/data-10011 /app/logs-10011

EXPOSE 10011

ENV DATA_DIR=/app/data-10011
ENV SERVER_PORT=10021

HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD curl -f http://localhost:10011/api/health || exit 1

CMD ["/usr/bin/supervisord", "-c", "/etc/supervisord.conf"]
