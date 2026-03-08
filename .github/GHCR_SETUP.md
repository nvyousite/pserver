# GitHub Container Registry 设置指南

本文档说明如何设置 GitHub Container Registry (GHCR) 来自动构建和发布 Docker 镜像。

## 前置要求

1. GitHub 账号
2. 启用 GitHub Actions 的仓库
3. Docker 安装在本地（用于手动推送）

## 自动推送设置（GitHub Actions）

### 1. 启用 GitHub Actions

确保你的仓库启用了 GitHub Actions：
- 进入仓库的 Settings > Actions > General
- 确保 "Actions permissions" 设置为 "Allow all actions and reusable workflows"

### 2. 配置工作流权限

- 进入 Settings > Actions > General
- 在 "Workflow permissions" 部分
- 选择 "Read and write permissions"
- 勾选 "Allow GitHub Actions to create and approve pull requests"

### 3. 触发构建

工作流会在以下情况自动触发：
- 推送到 `main` 或 `master` 分支
- 创建 Pull Request
- 创建标签（如 `v1.0.0`）
- 手动触发（在 Actions 页面）

### 4. 查看构建状态

- 进入仓库的 "Actions" 标签
- 查看 "Build and Push Docker Image" 工作流
- 点击具体的运行查看详细日志

## 镜像标签策略

工作流会自动生成以下标签：

- `latest` - 最新的 main/master 分支构建
- `main` 或 `master` - 对应分支的最新构建
- `v1.0.0` - 语义化版本标签
- `v1.0` - 主版本.次版本
- `v1` - 主版本
- `main-sha-abc123` - 分支名-提交哈希

## 手动推送

### 使用脚本推送

#### Linux/Mac
```bash
./push-to-ghcr.sh <github-username> [version]
```

#### Windows
```powershell
.\push-to-ghcr.ps1 -Username <github-username> [-Version <version>]
```

### 手动 Docker 命令

```bash
# 1. 登录
echo $GITHUB_TOKEN | docker login ghcr.io -u <username> --password-stdin

# 2. 构建
docker build -t ghcr.io/<username>/pserver:latest ./pserver

# 3. 推送
docker push ghcr.io/<username>/pserver:latest
```

## 设置镜像可见性

### 设置为公开（推荐）

1. 访问 https://github.com/<username>?tab=packages
2. 找到 `pserver` 包
3. 点击包名进入详情页
4. 点击右侧的 "Package settings"
5. 滚动到 "Danger Zone"
6. 点击 "Change visibility"
7. 选择 "Public"
8. 输入包名确认

### 私有镜像使用

如果保持私有，拉取时需要认证：

```bash
# 创建 token
# https://github.com/settings/tokens/new?scopes=read:packages

# 登录
echo $GITHUB_TOKEN | docker login ghcr.io -u <username> --password-stdin

# 拉取
docker pull ghcr.io/<username>/pserver:latest
```

## 使用镜像

### 公开镜像

```bash
# 拉取
docker pull ghcr.io/<username>/pserver:latest

# 运行
docker run -d -p 8000:8000 ghcr.io/<username>/pserver:latest
```

### 在 docker-compose.yml 中使用

```yaml
version: '3.8'

services:
  pserver:
    image: ghcr.io/<username>/pserver:latest
    ports:
      - "8000:8000"
    restart: unless-stopped
```

## 多架构支持

工作流配置支持以下架构：
- `linux/amd64` (x86_64)
- `linux/arm64` (ARM64/Apple Silicon)

Docker 会自动拉取适合你系统的镜像。

## 故障排除

### 推送失败：权限不足

确保：
1. 仓库的 Actions 权限设置正确
2. 工作流有 `packages: write` 权限

### 镜像拉取失败：未找到

1. 检查镜像名称是否正确
2. 如果是私有镜像，确保已登录
3. 检查标签是否存在

### 构建失败

1. 查看 Actions 日志
2. 检查 Dockerfile 语法
3. 确保所有依赖文件存在

## 清理旧镜像

GitHub 会自动保留所有版本的镜像。如需清理：

1. 进入包详情页
2. 点击 "Package settings"
3. 在版本列表中删除不需要的版本

或使用 GitHub API 自动清理旧版本。

## 参考链接

- [GitHub Container Registry 文档](https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-container-registry)
- [GitHub Actions 文档](https://docs.github.com/en/actions)
- [Docker 多架构构建](https://docs.docker.com/build/building/multi-platform/)
