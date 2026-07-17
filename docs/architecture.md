# Architecture

## 目标

系统面向企业安全生产知识库问答场景。大模型被视为不确定性 CPU，所有模型调用必须由应用层 Harness 治理链路包裹，覆盖输入拦截、知识路由、输出审计、审计追踪和可观测治理。

## 后端分层

```text
interfaces
  REST Controller, SSE Controller, DTO
application
  ChatApplicationService, KnowledgeApplicationService, AuditApplicationService
domain
  chat, knowledge, harness, audit
infrastructure
  persistence, vector, redis, llm, config
shared
  exception, response, tenant, time
```

Controller 只负责协议适配。应用服务负责编排领域能力、基础设施适配器和事务边界。领域层承载核心概念和规则。基础设施层封装数据库、向量库、Redis 和 LLM provider。

## Harness 治理链路

```text
POST /api/chat/stream
  -> Input Harness
  -> Retrieval Harness
  -> LLM Adapter
  -> Output Harness
  -> Async Audit Harness
  -> SSE events
```

### Input Harness

`InputSafetyInterceptor` 在 prompt 进入向量检索和 LLM 前执行。敏感词矩阵优先从 Redis 读取；Redis 不可用时使用内存矩阵降级。被拦截时不调用模型、不检索知识库，但仍写入审计日志并标记 `blocked=true`。

### Retrieval Harness

`KnowledgeRetrievalService` 是应用层知识路由入口。它按 `tenant_id` 隔离检索，从 pgvector 返回 topK chunks，并将命中 chunks 写入审计日志。Controller 不直接访问向量库。

### Output Harness

`OutputSanitizer` 对流式 token/chunk 实时审计。检测到不确定或高风险表达时，SSE 推送 `output_warning`。最终回答保留原始输出，并生成合规增强后的 `sanitized_output`。

### Audit Harness

每次问答都异步写入 `ai_audit_logs`。输入拦截、模型失败、向量库失败都必须留下审计轨迹。若 provider 无法返回 usage，则使用估算 token 并标记 `token_count_estimated=true`。

## SSE 事件

统一事件名：

- `guardrail_blocked`
- `retrieval_started`
- `retrieval_chunk`
- `model_token`
- `output_warning`
- `completed`
- `error`

每个 event data 均为 JSON。

## 数据存储

PostgreSQL 使用 pgvector 保存知识库 chunk embedding。Redis 用于敏感词矩阵缓存及后续低延迟治理数据。审计日志在 PostgreSQL 中独立保存，便于企业合规查询和离线分析。

## 前端结构

前端是单页面 B 端控制台：

```text
Sidebar + Header + Main Content
  KnowledgePage
  ChatWorkbenchPage
  AuditLogsPage
```

Chat 工作台使用 `fetch` + `ReadableStream` 解析 POST SSE，避免 `EventSource` 只能 GET 的限制。
