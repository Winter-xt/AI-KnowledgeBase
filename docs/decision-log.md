# Decision Log

本文档记录长期有效的架构决策。每条决策尽量包含背景、结论和影响，方便以后回看为什么这样设计。

## ADR-001: 采用 DDD 分层作为后端主结构

日期：2026-07-17

背景：

安全生产 AI 知识库会同时包含 HTTP API、SSE 流、知识库检索、LLM 调用、输入输出治理、审计落库等逻辑。如果直接堆在 Controller 或单个 Service 中，系统很快会变成难测试、难扩展、难审计的大块逻辑。

决策：

后端采用如下分层：

```text
interfaces -> application -> domain -> infrastructure
shared
```

影响：

- Controller 只做协议转换。
- Application Service 负责编排业务用例。
- Domain 层表达 Harness、Chat、Knowledge、Audit 的核心模型。
- Infrastructure 层隔离 PostgreSQL、Redis、pgvector、LLM provider 等实现细节。

## ADR-002: 把 Harness Engineering 作为项目核心约束

日期：2026-07-17

背景：

本项目面向企业安全生产场景，输出内容可能影响合规判断和现场操作。大模型输出存在不确定性，不能直接暴露给业务用户。

决策：

所有模型调用必须经过 Harness 治理链路：

```text
Input Harness
-> Retrieval Harness
-> LLM Adapter
-> Output Harness
-> Audit Harness
```

影响：

- 输入违规时不调用模型、不检索知识库，但仍写审计日志。
- 检索必须按租户隔离，命中 chunk 必须可追踪。
- 输出必须保留原文，同时生成治理后的 `sanitized_output`。
- 模型失败、检索失败、输入拦截都必须留下审计轨迹。

## ADR-003: 使用 PostgreSQL pgvector 存储知识库向量

日期：2026-07-17

背景：

MVP 阶段需要快速落地向量检索，同时保持数据结构简单、部署成本可控，并能和审计表、文档表共用事务型数据库能力。

决策：

使用 PostgreSQL + pgvector 存储知识库 chunk embedding。

影响：

- `knowledge_chunks.embedding` 使用 `vector(1536)`。
- 使用 HNSW 索引加速向量检索。
- `tenant_id` 必须存在于文档表、chunk 表和审计表中。
- 后续如果检索规模增长，可以再评估专用向量数据库。

## ADR-004: 前端使用 fetch + ReadableStream 解析 SSE

日期：2026-07-17

背景：

AI 问答需要通过 POST 提交 `tenantId`、`userId`、`prompt`、`knowledgeBaseId`，并接收服务端流式事件。浏览器原生 `EventSource` 主要适合 GET 场景。

决策：

前端 ChatWorkbench 使用 `fetch` + `ReadableStream` 解析 `text/event-stream`。

影响：

- 支持 POST 请求体。
- 前端需要自行解析 SSE event 和 data。
- 后端事件名必须稳定，方便前端状态机处理。

## ADR-005: 跨设备记忆沉淀到仓库文档

日期：2026-07-17

背景：

用户的工作电脑和当前电脑不是同一台，仅依赖聊天记录不稳定，也不利于项目长期演进。

决策：

将长期有效的项目背景、架构决策、学习笔记和会话进展写入 `docs/`。

影响：

- 代码通过 Git 同步。
- 项目上下文通过文档同步。
- 聊天记录只作为过程材料，不作为唯一知识来源。

