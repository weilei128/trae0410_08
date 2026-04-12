@echo off
setlocal enabledelayedexpansion

set PORT=10012
set SERVER=49.235.161.106
set SERVER_USER=root
set IMAGE_NAME=user-management-%PORT%
set CONTAINER_NAME=user-management-%PORT%
set DEPLOY_DIR=/opt/app-%PORT%

echo ========================================
echo  Local Build and Upload Script
echo  Port: %PORT%
echo ========================================

echo [1/4] Building Docker image locally...
docker build -t %IMAGE_NAME%:latest .
if errorlevel 1 (
    echo Error: Docker build failed!
    exit /b 1
)

echo [2/4] Saving Docker image to tar file...
docker save -o %IMAGE_NAME%.tar %IMAGE_NAME%:latest
if errorlevel 1 (
    echo Error: Docker save failed!
    exit /b 1
)

echo [3/4] Uploading image to server...
scp %IMAGE_NAME%.tar %SERVER_USER%@%SERVER%:%DEPLOY_DIR%/
if errorlevel 1 (
    echo Error: SCP upload failed!
    exit /b 1
)

echo [4/4] Cleaning up local tar file...
del %IMAGE_NAME%.tar

echo ========================================
echo  Upload completed successfully!
echo ========================================
