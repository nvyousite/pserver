# Polymarket Proxy Server

基于 FastAPI 的 Polymarket API 代理服务器。

## 功能特性

- 支持所有 HTTP 方法（GET, POST, PUT, DELETE, PATCH, OPTIONS, HEAD）
- 完整转发请求路径、查询参数、请求头和请求体
- 自动处理压缩和解压缩
- 详细的日志记录
- 错误处理和超时控制

## 本地运行

### 使用 Python 直接运行

```bash
# 安装依赖
pip install -r requirements.txt

# 运行服务器
python server.py
```

## Docker 部署

### 方式一：从 GitHub Container Registry 拉取（推荐）

```bash
# 拉取最新版本
docker pull ghcr.io/<your-github-username>/pserver:latest

# 运行容器
docker run -d \
  --name polymarket-proxy \
  -p 8000:8000 \
  --restart unless-stopped \
  ghcr.io/<your-github-username>/pserver:latest
```

### 方式二：使用 Docker Compose（推荐）

```bash
# 构建并启动
docker-compose up -d

# 查看日志
docker-compose logs -f

# 停止服务
docker-compose down
```

### 方式三：本地构建 Docker 镜像

```bash
# 构建镜像
docker build -t polymarket-proxy .

# 运行容器
docker run -d \
  --name polymarket-proxy \
  -p 8000:8000 \
  --restart unless-stopped \
  polymarket-proxy

# 查看日志
docker logs -f polymarket-proxy

# 停止容器
docker stop polymarket-proxy

# 删除容器
docker rm polymarket-proxy
```

## 使用方式

服务器启动后会监听 `http://0.0.0.0:8000`，所有请求会被转发到 `https://clob.polymarket.com`。

### 示例

```bash
# 查看服务状态
curl http://localhost:8000/

# 代理请求
curl http://localhost:8000/api/orders
```

## 配置

### 修改目标服务器

编辑 `server.py` 中的 `TARGET_URL` 变量：

```python
TARGET_URL = "https://your-target-server.com"
```

### 修改端口

在 `docker-compose.yml` 中修改端口映射：

```yaml
ports:
  - "9000:8000"  # 将本地 9000 端口映射到容器 8000 端口
```

或在 Docker 命令中指定：

```bash
docker run -d -p 9000:8000 polymarket-proxy
```

## 资源限制

默认配置：
- CPU 限制: 1 核心
- 内存限制: 512MB
- CPU 预留: 0.5 核心
- 内存预留: 256MB

可在 `docker-compose.yml` 中调整。

## 日志管理

日志配置：
- 最大文件大小: 10MB
- 保留文件数: 3

查看日志：
```bash
docker-compose logs -f pserver
```

## 故障排除

### 容器无法启动

```bash
# 查看详细日志
docker-compose logs pserver

# 检查端口占用
netstat -ano | findstr :8000  # Windows
lsof -i :8000                 # Linux/Mac
```

### 请求超时

检查目标服务器是否可访问，或增加超时时间（在 `server.py` 中修改 `timeout` 参数）。

### 查看容器状态

```bash
# 查看运行中的容器
docker ps

# 查看所有容器（包括停止的）
docker ps -a

# 查看容器日志
docker logs -f <container-id>
```

## 依赖项

- Python 3.12
- FastAPI
- httpx
- loguru
- uvicorn

## 推送到 GitHub Container Registry

### 自动推送（GitHub Actions）

当你推送代码到 `main` 或 `master` 分支，或创建标签时，GitHub Actions 会自动构建并推送镜像到 GHCR。

### 手动推送

#### Linux/Mac

```bash
# 给脚本添加执行权限
chmod +x push-to-ghcr.sh

# 推送最新版本
./push-to-ghcr.sh <your-github-username>

# 推送指定版本
./push-to-ghcr.sh <your-github-username> v1.0.0
```

#### Windows (PowerShell)

```powershell
# 推送最新版本
.\push-to-ghcr.ps1 -Username <your-github-username>

# 推送指定版本
.\push-to-ghcr.ps1 -Username <your-github-username> -Version v1.0.0
```

### 获取 GitHub Token

1. 访问 https://github.com/settings/tokens/new
2. 勾选 `write:packages` 权限
3. 生成 token
4. 在推送脚本提示时输入 token

### 设置镜像为公开

1. 访问 https://github.com/<your-username>?tab=packages
2. 找到 `pserver` 包
3. 点击 "Package settings"
4. 在 "Danger Zone" 中选择 "Change visibility"
5. 设置为 "Public"

