import httpx
from fastapi import FastAPI, Request, Response
from fastapi.responses import JSONResponse
from loguru import logger

app = FastAPI(title="Polymarket Proxy Server")

# 目标服务器
TARGET_URL = "https://clob.polymarket.com"

# 创建 httpx 客户端
client = httpx.AsyncClient(
    timeout=30.0,
    follow_redirects=True
)


@app.api_route("/{path:path}", methods=["GET", "POST", "PUT", "DELETE", "PATCH", "OPTIONS", "HEAD"])
async def proxy(path: str, request: Request):
    """
    代理所有请求到目标服务器
    """
    try:
        # 构建目标 URL
        target_url = f"{TARGET_URL}/{path}"
        
        # 获取查询参数
        query_params = dict(request.query_params)
        
        # 获取请求头（排除 host 和压缩相关的头）
        headers = dict(request.headers)
        headers.pop("host", None)
        # 移除这些头以避免压缩问题
        headers.pop("accept-encoding", None)
        headers.pop("content-length", None)
        headers.pop("transfer-encoding", None)
        
        # 获取请求体
        body = await request.body()
        
        # 记录请求信息
        logger.info(f"代理请求: {request.method} {target_url}")
        logger.debug(f"查询参数: {query_params}")
        logger.debug(f"请求头: {headers}")
        if body:
            logger.debug(f"请求体: {body[:200]}")  # 只记录前200字节
        
        # 发送请求到目标服务器
        response = await client.request(
            method=request.method,
            url=target_url,
            params=query_params,
            headers=headers,
            content=body
        )
        
        # 记录响应信息
        logger.info(f"响应状态: {response.status_code}")
        logger.debug(f"响应头: {dict(response.headers)}")
        
        # 准备响应头（移除可能导致问题的头）
        response_headers = dict(response.headers)
        response_headers.pop("content-encoding", None)
        response_headers.pop("content-length", None)
        response_headers.pop("transfer-encoding", None)
        
        # 返回响应
        return Response(
            content=response.content,
            status_code=response.status_code,
            headers=response_headers,
            media_type=response.headers.get("content-type")
        )
        
    except httpx.TimeoutException:
        logger.error(f"请求超时: {target_url}")
        return JSONResponse(
            status_code=504,
            content={"error": "Gateway Timeout", "message": "请求目标服务器超时"}
        )
    except httpx.RequestError as e:
        logger.error(f"请求错误: {e}")
        return JSONResponse(
            status_code=502,
            content={"error": "Bad Gateway", "message": str(e)}
        )
    except Exception as e:
        logger.exception(f"代理服务器错误: {e}")
        return JSONResponse(
            status_code=500,
            content={"error": "Internal Server Error", "message": str(e)}
        )


@app.on_event("shutdown")
async def shutdown_event():
    """关闭时清理资源"""
    await client.aclose()


@app.get("/")
async def root():
    """根路径"""
    return {
        "service": "Polymarket Proxy Server",
        "target": TARGET_URL,
        "status": "running"
    }


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
