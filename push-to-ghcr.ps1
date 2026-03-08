# GitHub Container Registry 推送脚本 (PowerShell)
# 使用方法: .\push-to-ghcr.ps1 -Username <github-username> [-Version <version>]
# 示例: .\push-to-ghcr.ps1 -Username myusername -Version v1.0.0

param(
    [Parameter(Mandatory=$true)]
    [string]$Username,
    
    [Parameter(Mandatory=$false)]
    [string]$Version = "latest"
)

$ErrorActionPreference = "Stop"

$ImageName = "pserver"
$Registry = "ghcr.io"
$FullImageName = "$Registry/$Username/$ImageName"

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "推送 Docker 镜像到 GitHub Container Registry" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "用户名: $Username"
Write-Host "镜像名: $ImageName"
Write-Host "版本: $Version"
Write-Host "完整镜像名: ${FullImageName}:${Version}"
Write-Host "==========================================" -ForegroundColor Cyan

# 登录到 GitHub Container Registry
Write-Host ""
Write-Host "步骤 1: 登录到 GitHub Container Registry" -ForegroundColor Yellow
Write-Host "请输入你的 GitHub Personal Access Token (需要 write:packages 权限)" -ForegroundColor Yellow
Write-Host "Token 获取地址: https://github.com/settings/tokens/new?scopes=write:packages" -ForegroundColor Yellow
Write-Host ""

docker login $Registry -u $Username
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ 登录失败" -ForegroundColor Red
    exit 1
}

# 构建镜像
Write-Host ""
Write-Host "步骤 2: 构建 Docker 镜像" -ForegroundColor Yellow
docker build -t "${FullImageName}:${Version}" .
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ 构建失败" -ForegroundColor Red
    exit 1
}

# 如果版本不是 latest，也打上 latest 标签
if ($Version -ne "latest") {
    Write-Host ""
    Write-Host "步骤 3: 添加 latest 标签" -ForegroundColor Yellow
    docker tag "${FullImageName}:${Version}" "${FullImageName}:latest"
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ 标签添加失败" -ForegroundColor Red
        exit 1
    }
}

# 推送镜像
Write-Host ""
Write-Host "步骤 4: 推送镜像到 GitHub Container Registry" -ForegroundColor Yellow
docker push "${FullImageName}:${Version}"
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ 推送失败" -ForegroundColor Red
    exit 1
}

if ($Version -ne "latest") {
    docker push "${FullImageName}:latest"
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ 推送 latest 标签失败" -ForegroundColor Red
        exit 1
    }
}

Write-Host ""
Write-Host "==========================================" -ForegroundColor Green
Write-Host "✅ 推送成功！" -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Green
Write-Host "镜像地址:"
Write-Host "  ${FullImageName}:${Version}"
if ($Version -ne "latest") {
    Write-Host "  ${FullImageName}:latest"
}
Write-Host ""
Write-Host "使用方法:"
Write-Host "  docker pull ${FullImageName}:${Version}"
Write-Host "  docker run -d -p 8000:8000 ${FullImageName}:${Version}"
Write-Host ""
Write-Host "查看镜像: https://github.com/${Username}?tab=packages"
Write-Host "==========================================" -ForegroundColor Green
