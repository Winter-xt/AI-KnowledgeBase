# Session Summary

本文档记录和 Codex 协作过程中的重要结论、验证结果和下一步计划。它不是详细聊天记录，而是适合跨设备恢复状态的项目摘要。

## 2026-07-08: Phase 1 检查

目标：

检查当前项目是否忠实实现原始提示词中的 Phase 1。

结论：

- Phase 1 基本可以验收。
- 后端 Maven / Spring Boot 3 骨架存在。
- 前端 React / Vite / TypeScript / Tailwind 骨架存在。
- DDD 目录边界完整。
- `docs/architecture.md` 覆盖 Harness 思想。
- `docker-compose.yml` 包含 PostgreSQL pgvector 和 Redis。
- `schema.sql` 包含 `knowledge_documents`、`knowledge_chunks`、`ai_audit_logs`、`tenant_id`、`vector(1536)` 和 HNSW 索引。

验证：

```bash
cd backend
mvn test
```

结果：通过。

```bash
cd frontend
npm install
npm run build
```

结果：安装依赖后通过。

注意事项：

- 前端 `App.tsx` 中存在“将在 Phase 5 接入”的展示文案，不影响构建，但长期交付上可以改成更正式的骨架状态文案。

## 2026-07-15: 学习 Claude Code 编程思想

背景：

用户想通过 Claude Code 分析资料学习 AI Coding Agent 的编程思想，但 TypeScript 语法阅读门槛较高。

结论：

不要先硬读 TypeScript 语法。先学习架构思想：

- Agent Loop
- Tool Runtime
- Permission / Sandbox
- Context Engineering
- Harness Pipeline
- Audit Trail

已讲解主题：

- Agent Loop：模型不是终点，而是循环中的决策节点。
- Tool Runtime：工具不是普通函数，模型只能请求调用工具，系统决定是否执行。

对本项目的启发：

- `ChatApplicationService` 后续可演进为 AI 编排入口。
- `KnowledgeRetrievalService` 是 Retrieval Harness 的雏形。
- 后续可以引入 `AiOrchestrationEngine`、`ToolRuntime`、`ContextManager` 等概念。

## 2026-07-17: 跨设备长期记忆

背景：

用户的工作电脑和当前电脑不是同一台，希望工作时也能看到项目内容和聊天沉淀。

建议：

- 项目代码通过 Git 私有仓库同步。
- 长期有效的聊天结论沉淀到 `docs/`。
- 聊天记录用于过程追溯，项目文档用于长期记忆。

新增文档：

- `docs/project-memory.md`
- `docs/decision-log.md`
- `docs/learning-notes.md`
- `docs/session-summary.md`

## 当前下一步

建议下一步进入 Phase 2：

- 定义领域核心类型。
- 实现 Harness 接口模型。
- 建立共享异常体系和全局异常处理。
- 增加单元测试。
- 保证 `mvn test` 通过。

