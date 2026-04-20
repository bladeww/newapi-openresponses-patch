# new-api 本地补丁说明（修复 OpenAI Responses stream completed.output 为空）

## 背景

在 `QuantumNous/new-api` 的 `/v1/responses` 流式模式下，SSE 增量事件里已经包含了完整文本：

- `response.output_text.delta`
- `response.output_text.done`
- `response.output_item.done`

但最终的 `response.completed.response.output` 可能仍然是空数组 `[]`。

这会导致某些下游客户端（例如 OpenClaw）在最终组装 assistant message 时拿到空内容，表现为：

- session 中 `content: []`
- 前端显示“Agent couldn't generate a response”

## 本补丁做了什么

补丁位置：

- `relay/channel/openai/relay_responses.go`

补丁逻辑：

- 继续沿用原本对 `response.output_text.delta` 的文本累积
- 当收到 `response.completed` 且 `response.output` 为空时
- 将已累积的文本回填到 `response.completed.response.output`

这样可让依赖 `completed.response.output` 的客户端正常获取最终回复文本。

## 文件

- `new-api-openresponses.patch`：补丁文件
- `release/windows-x64/`：可直接运行的 Windows x64 发布包
- `release/linux-x64/`：可直接运行的 Linux x64 发布包

## 本地编译步骤

下面以 Linux / macOS + Docker 为例。

### 1. clone 项目

```bash
git clone https://github.com/QuantumNous/new-api.git
cd new-api
```

### 2. 应用补丁

把补丁文件复制到仓库外或仓库内，然后执行：

```bash
git apply /path/to/new-api-openresponses.patch
```

检查是否生效：

```bash
git diff
```

### 3. 先构建前端 dist

> 说明：`new-api` 的 Go 编译依赖 `web/dist`，所以必须先做这一步。

```bash
docker run --rm \
  -v "$PWD":/src \
  -w /src/web \
  oven/bun:1 \
  sh -lc 'bun install && DISABLE_ESLINT_PLUGIN=true VITE_REACT_APP_VERSION=$(cat ../VERSION) bun run build'
```

构建成功后确认：

```bash
ls -lah web/dist
```

### 4. 编译 patched 二进制

```bash
docker run --rm \
  -v "$PWD":/src \
  -v "$PWD":/out \
  -w /src \
  golang:1.26.1-alpine \
  sh -lc 'apk add --no-cache git build-base >/dev/null && /usr/local/go/bin/go mod download && CGO_ENABLED=0 /usr/local/go/bin/go build -o /out/new-api-patched .'
```

成功后会在当前目录得到：

- `new-api-patched`

### 5. 可选：构建自定义镜像

如果你想在本地直接做镜像，而不是只拿二进制：

```bash
docker build -t new-api:patched .
```

如果完整镜像构建失败，优先使用上面的“先 bun build，再 go build”的分步方式排查。

## 测试方式

### 1. 启一个测试实例（不要先覆盖正式实例）

```bash
docker run --rm -p 3001:3000 \
  -v /your/data/dir:/data \
  -v "$PWD/new-api-patched":/new-api \
  --entrypoint /new-api \
  debian:bookworm-slim
```
```

如果你更习惯基于原镜像测试，也可以：

```bash
docker run --rm -p 3001:3000 \
  -v /your/data/dir:/data \
  -v "$PWD/new-api-patched":/new-api \
  --entrypoint /new-api \
  calciumion/new-api:latest
```

### 2. 验证 `/v1/responses` stream

```bash
curl -N http://127.0.0.1:3001/v1/responses \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <你的key>" \
  -d '{
    "model": "gpt-5.4",
    "input": "请只回复：流式测试正常",
    "stream": true
  }'
```

重点看最后的：

- `event: response.completed`

期望：

- `response.output` 不再是 `[]`
- 而是含有完整 assistant message

## 回滚

如果补丁效果不理想：

```bash
git restore relay/channel/openai/relay_responses.go
rm -rf web/dist new-api-patched
```

## 备注

我已经把对应问题提交到了 upstream issue：

- https://github.com/QuantumNous/new-api/issues/4362

如果 upstream 后续修复，这个本地补丁就可以废弃。

## 2026-04-20 更新

本仓库在 2026-04-20 重新基于本地 fresh build 做了一次完整验证。

本次实际完成的内容：

- 重新构建了 `QuantumNous/new-api` 的真实 `web/dist`
- 重新编译并启动了补丁后的 `new-api-patched`
- 清理了仅用于本地验证的临时改动，只保留 `/v1/responses` 的补丁
- 重新对 `http://127.0.0.1:3001/v1/responses` 做了流式验证

验证条件：

- 请求方式：`POST /v1/responses`
- 模型：`gpt-5.4`
- `stream: true`

验证结果：

- 收到了最终事件 `event: response.completed`
- 最终 `response.output` 长度为 `1`
- 最终 `response.output` 不再是空数组 `[]`
- `response.output` 中包含完整 assistant message

实际观测到的最终结果片段：

```json
{
  "type": "response.completed",
  "response": {
    "status": "completed",
    "output": [
      {
        "type": "message",
        "status": "completed",
        "role": "assistant",
        "content": [
          {
            "type": "output_text",
            "text": "Hello! How can I help?",
            "annotations": []
          }
        ]
      }
    ]
  }
}
```

结论：

- 在去掉本地辅助改动后，补丁依然生效
- `response.completed.response.output` 已被正确回填
