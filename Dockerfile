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

RUN apk add --no-cache nginx curl

COPY --from=backend-build /app/target/*.jar /app/backend.jar
COPY --from=frontend-build /app/dist /usr/share/nginx/html
COPY nginx-standalone.conf /etc/nginx/conf.d/default.conf

RUN mkdir -p /app/data /app/logs && \
    echo '#!/bin/sh' > /app/start.sh && \
    echo 'nginx' >> /app/start.sh && \
    echo 'java -jar /app/backend.jar --server.port=${SERVER_PORT} --data.dir=${DATA_DIR}' >> /app/start.sh && \
    chmod +x /app/start.sh

EXPOSE ${SERVER_PORT}

ENV SERVER_PORT=10012
ENV DATA_DIR=/app/data

HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD curl -f http://localhost:${SERVER_PORT}/api/health || exit 1

CMD ["/app/start.sh"]
