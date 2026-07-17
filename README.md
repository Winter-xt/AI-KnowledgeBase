# Safety Production AI Knowledge Base

面向 B 端企业收费的安全生产 AI 原生知识库系统 Web MVP。

本仓库按阶段交付。当前完成 Phase 1：项目骨架与架构文档。

## 技术栈

- Backend: Java 17, Spring Boot 3, Maven, PostgreSQL pgvector, Redis, LangChain4j
- Frontend: React, Vite, TypeScript, Tailwind CSS, Lucide Icons
- Protocol: REST, Spring `SseEmitter` text/event-stream

## 目录

```text
safety-ai-kb/
  backend/                 Spring Boot 3 后端
  frontend/                React + Vite 前端
  docs/                    架构文档、决策日志、学习笔记、会话摘要
  docker-compose.yml       PostgreSQL pgvector + Redis
```

## 长期记忆文档

- [Architecture](docs/architecture.md)：系统架构与 Harness 治理链路。
- [Project Memory](docs/project-memory.md)：跨设备恢复项目背景和当前阶段。
- [Decision Log](docs/decision-log.md)：长期有效的架构决策记录。
- [Learning Notes](docs/learning-notes.md)：Java 架构师与 LLM 应用工程学习笔记。
- [Session Summary](docs/session-summary.md)：和 Codex 协作后的关键结论与下一步。

## Phase 1 验证

启动基础设施：

```bash
docker compose up -d
```

验证后端可编译：

```bash
cd backend
mvn test
```

验证前端可构建：

```bash
cd frontend
npm install
npm run build
```

本阶段只建立可运行骨架、目录边界和数据库 schema，不实现 Phase 2 及后续业务逻辑。
