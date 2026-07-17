# Project Memory

本文档保存项目长期上下文。它用于跨设备、跨会话恢复项目认知，避免重要背景只留在聊天记录里。

## 项目定位

`safety-ai-kb` 是一个面向 B 端企业收费的安全生产 AI 原生知识库系统 MVP。

系统不是普通知识库问答，而是以 Harness Engineering 为核心治理思想的 LLM 应用：

```text
大模型是不确定性的 CPU，不能裸奔调用。
应用层必须对输入、检索、工具、输出和审计进行工程治理。
```

## 当前阶段

当前项目处于 Phase 1 之后：

- 已建立后端 Spring Boot 3 / Java 17 Maven 骨架。
- 已建立前端 React / Vite / TypeScript / Tailwind 骨架。
- 已建立 DDD 分层目录边界。
- 已提供 PostgreSQL pgvector + Redis 的 `docker-compose.yml`。
- 已提供数据库 schema，包含知识库、chunk 和 AI 审计日志表。
- 后端 `mvn test` 已验证通过。
- 前端在执行 `npm install` 后 `npm run build` 已验证通过。

## 核心业务范围

MVP 包含三个核心页面：

- 知识库页面：文件上传、文档列表、向量化状态、chunk 数量、上传时间。
- AI 问答工作台：安全生产问答、SSE 流式回答、命中 chunk、Harness 状态。
- 审计日志看板：按租户和用户查询 AI 问答审计日志。

## 技术栈

后端：

- Java 17
- Spring Boot 3
- Maven
- LangChain4j
- PostgreSQL + pgvector
- Redis
- Spring `SseEmitter`
- Jackson
- Bean Validation

前端：

- React
- Vite
- TypeScript
- Tailwind CSS
- Lucide Icons
- `fetch` + `ReadableStream` 解析 POST SSE

## 架构边界

后端采用 DDD 分层：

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

基本原则：

- Controller 只做协议适配。
- Application Service 负责编排用例和事务边界。
- Domain 层表达核心规则和概念。
- Infrastructure 层封装数据库、Redis、向量库和 LLM provider。
- 任何 LLM 调用都必须进入 Harness 治理链路。

## Harness 基线

必须落地的治理组件：

- Input Harness：输入安全拦截，敏感词优先 Redis，Redis 不可用时内存降级。
- Retrieval Harness：知识检索必须按 `tenant_id` 隔离，命中 chunk 必须进入审计。
- Output Harness：对模型流式输出进行风险表达审计，并保留原始输出。
- Audit Harness：每一次问答都异步写入审计日志，包括拦截、失败和正常完成。

## SSE 协议

统一事件名：

- `guardrail_blocked`
- `retrieval_started`
- `retrieval_chunk`
- `model_token`
- `output_warning`
- `completed`
- `error`

每个 event data 必须是 JSON。

## 近期下一步

优先进入 Phase 2：

- 建立 `domain/harness`、`domain/chat`、`domain/audit`、`domain/knowledge` 核心类型。
- 建立 shared exception。
- 建立 `GlobalExceptionHandler`。
- 增加单元测试并保证 `mvn test` 通过。

