# Learning Notes

本文档记录 Java 架构师与 LLM Application Engineering 的学习笔记。目标不是堆概念，而是把每个概念落回 `safety-ai-kb` 项目。

## 1. Agent Loop

一句话：

```text
普通 LLM 应用是问模型一次；Agent 应用是模型、工具、观察、上下文之间的循环。
```

基本流程：

```text
用户目标
-> 构建上下文
-> 调用模型
-> 如果模型请求工具
-> 执行工具
-> 工具结果加入上下文
-> 再次调用模型
-> 直到产生最终答案
```

Java 架构类比：

```java
public AgentResponse run(AgentRequest request) {
    AgentContext context = AgentContext.from(request);

    while (!context.isFinished()) {
        ModelOutput output = modelClient.call(context.messages());

        if (output.hasToolCall()) {
            ToolResult result = toolRuntime.execute(output.toolCall(), context);
            context.addToolResult(result);
            continue;
        }

        return AgentResponse.finalAnswer(output.text());
    }

    return AgentResponse.failed("Agent loop exceeded max steps");
}
```

对本项目的启发：

- `ChatApplicationService` 不应长期停留在“调用一次模型”的层次。
- 后续可以演进出 `AiOrchestrationEngine`、`AgentLoop`、`ToolRuntime`、`ContextManager`。
- RAG 是 Agent 的一个能力，不是全部架构。

## 2. Tool Runtime

一句话：

```text
Tool 是能力，Tool Runtime 是让模型安全使用外部能力的执行系统。
```

工具不能裸调，因为模型可能：

- 参数错误。
- 越权访问其他租户数据。
- 调用高风险能力。
- 重复执行动作。
- 把用户输入中的恶意内容当成指令。

标准流程：

```text
ToolCall
-> 找工具
-> 参数校验
-> 租户隔离
-> 权限检查
-> 风险分级
-> 执行前审计
-> 执行工具
-> 结果脱敏/裁剪
-> 执行后审计
-> ToolResult 回填上下文
```

Java 架构类比：

```java
public interface AiTool<I, O> {
    String name();
    ToolSchema schema();
    ToolRiskLevel riskLevel();
    O execute(I input, ToolExecutionContext context);
}

public interface ToolRuntime {
    ToolResult execute(ToolCall call, AgentContext context);
}
```

对本项目的启发：

- `KnowledgeRetrievalService` 可以视为 Retrieval Harness，也可以在后续演进为 `KnowledgeSearchTool`。
- Harness 不只包模型，也要包工具。
- 模型只能请求调用工具，系统必须决定是否执行工具。

## 3. Context Engineering

一句话：

```text
上下文不是越多越好，而是一种需要预算、压缩、排序和审计的工程资源。
```

在 RAG 中常见误区：

- 把 topK chunk 全塞给模型。
- 不区分“进入 prompt 的上下文”和“只进入审计的证据”。
- 不控制历史消息长度。
- 不记录知识来源。

本项目应该关注：

- 哪些 chunk 进入 prompt。
- 哪些 chunk 只进入 `retrieved_chunks` 审计字段。
- chunk 是否属于当前 `tenant_id`。
- prompt 中是否明确要求模型基于企业制度和国家标准回答。
- 当上下文不足时，模型应明确提示无法确认，而不是编造。

## 4. Java 架构师视角

AI 原生应用仍然要遵守工程边界：

- Controller 不承载业务编排。
- Application Service 表达用例。
- Domain 层沉淀规则。
- Infrastructure 层承接外部系统。
- 审计和可观测性不是附加项，而是业务能力的一部分。

对本项目来说，优秀的后端结构应该逐步形成：

```text
ChatController
-> ChatApplicationService
-> AiOrchestrationEngine
-> InputHarness
-> RetrievalHarness / ToolRuntime
-> ModelClient
-> OutputHarness
-> AuditService
```

## 5. 持续学习问题

后续每次看 Claude Code 或其他 Agent 项目时，优先问：

- 任务主循环在哪里？
- 工具如何注册？
- 工具调用前做了哪些校验？
- 权限在哪里判断？
- 上下文如何增长、裁剪和恢复？
- 输出如何审计？
- 失败如何记录？
- 哪些东西属于平台能力，哪些属于业务能力？

