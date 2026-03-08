#!/bin/bash

# GitHub Container Registry 推送脚本
# 使用方法: ./push-to-ghcr.sh <github-username> <version>
# 示例: ./push-to-ghcr.sh myusername v1.0.0

set -e

# 检查参数
if [ $# -lt 1 ]; then
    echo "使用方法: $0 <github-username> [version]"
    echo "示例: $0 myusername v1.0.0"
    exit 1
fi

GITHUB_USERNAME=$1
VERSION=${2:-latest}
IMAGE_NAME="pserver"
REGISTRY="ghcr.io"
FULL_IMAGE_NAME="${REGISTRY}/${GITHUB_USERNAME}/${IMAGE_NAME}"

echo "=========================================="
echo "推送 Docker 镜像到 GitHub Container Registry"
echo "=========================================="
echo "用户名: ${GITHUB_USERNAME}"
echo "镜像名: ${IMAGE_NAME}"
echo "版本: ${VERSION}"
echo "完整镜像名: ${FULL_IMAGE_NAME}:${VERSION}"
echo "=========================================="

# 登录到 GitHub Container Registry
echo ""
echo "步骤 1: 登录到 GitHub Container Registry"
echo "请输入你的 GitHub Personal Access Token (需要 write:packages 权限)"
echo "Token 获取地址: https://github.com/settings/tokens/new?scopes=write:packages"
echo ""
docker login ${REGISTRY} -u ${GITHUB_USERNAME}

# 构建镜像
echo ""
echo "步骤 2: 构建 Docker 镜像"
docker build -t ${FULL_IMAGE_NAME}:${VERSION} .

# 如果版本不是 latest，也打上 latest 标签
if [ "${VERSION}" != "latest" ]; then
    echo ""
    echo "步骤 3: 添加 latest 标签"
    docker tag ${FULL_IMAGE_NAME}:${VERSION} ${FULL_IMAGE_NAME}:latest
fi

# 推送镜像
echo ""
echo "步骤 4: 推送镜像到 GitHub Container Registry"
docker push ${FULL_IMAGE_NAME}:${VERSION}

if [ "${VERSION}" != "latest" ]; then
    docker push ${FULL_IMAGE_NAME}:latest
fi

echo ""
echo "=========================================="
echo "✅ 推送成功！"
echo "=========================================="
echo "镜像地址:"
echo "  ${FULL_IMAGE_NAME}:${VERSION}"
if [ "${VERSION}" != "latest" ]; then
    echo "  ${FULL_IMAGE_NAME}:latest"
fi
echo ""
echo "使用方法:"
echo "  docker pull ${FULL_IMAGE_NAME}:${VERSION}"
echo "  docker run -d -p 8000:8000 ${FULL_IMAGE_NAME}:${VERSION}"
echo ""
echo "查看镜像: https://github.com/${GITHUB_USERNAME}?tab=packages"
echo "=========================================="
