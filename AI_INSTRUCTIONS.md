<!-- CONSTITUTIONAL_DOC: true -->
<!-- LAST_STRUCTURAL_CHANGE: 2026-03-17 -->
<!-- MODIFICATION_POLICY: 仅允许结构级变更（新增/删除顶层模块、技术栈版本、红线规则）。常规功能迭代、样式调整、日常进度等禁止写入本文件。 -->

# AI 开发指令集 — tennis-app-redesign

> **全局约束提示**：本文件是 `tennis-app-redesign` 项目级红线规则。在开展工作前，您应默认已阅读过根目录下的 `WORKSPACE_INSTRUCTIONS.md`。

---

## 1. 项目概览
- **项目名称**: tennis-app-redesign
- **当前状态**: 初始搭建
- **架构模式**: [待定义: 扁平结构 / repos 分仓结构]

## 2. 目录规范
- `AI_INSTRUCTIONS.md`: 项目规则入口（宪章型文档，受保护）。
- `.agent/knowledge/`: 存放 PRD、架构图等 Agent 高密度知识。
- `.agent/prompts/`: 存放项目专用 Prompt 模板。
- `.agent/skills/`: 本项目私有技能或同步自全局的专业技能库。
- `.agent/workflows/`: 工作流定义（含 /doc-update 等）。
- `assets/`: 项目多模态资产库 (design/ raw/ system/)。
- `docs/`: 结构化参考文档（架构说明、设计规范），人类与 Agent 共用（宪章型，受保护）。

## 3. 技能使用
- 在涉及技术专项时，必须使用 `.agent/skills/`。
- 调用任何技能前，必须阅读其 `SKILL.md`。

## 4. 开发规则
- 遵循全局 Git 提交规范。

## 5. Agent 工作流程
1. **开始工作前**：读取本文件。

---
