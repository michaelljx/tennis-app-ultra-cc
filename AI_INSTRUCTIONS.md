<!-- CONSTITUTIONAL_DOC: true -->
<!-- LAST_STRUCTURAL_CHANGE: 2026-03-17 -->
<!-- MODIFICATION_POLICY: 仅允许结构级变更（新增/删除顶层模块、技术栈版本、红线规则）。常规功能迭代、样式调整、日常进度等禁止写入本文件。 -->

# AI 开发指令集 — tennis-app-redesign

> **全局约束提示**：本文件是 `tennis-app-redesign` 项目级红线规则。在开展工作前，您应默认已阅读过根目录下的 `WORKSPACE_INSTRUCTIONS.md`。

---

## 1. 项目概览
- **项目名称**: tennis-app-redesign
- **当前状态**: Phase 1 已完成 ✅ — 代码质量基础（TypeScript 严格模式 + 组件复用 + 错误边界 + Build 通过）
- **架构模式**: Next.js App Router (Monorepo)
- **设计风格**: 暗色主题 + 金棕色调 iOS 风格
- **目标平台**: iOS (SwiftUI ✅ 已确认) + Web (Next.js) + 后端 (Supabase)

## 2. 核心技术栈
| 层级 | 技术 | 版本 |
|------|------|------|
| Framework | Next.js (App Router) | ^15.4.9 |
| Language | TypeScript (strict) | 5.9.3 |
| Styling | Tailwind CSS v4 | 4.1.11 |
| State (计划) | Zustand | Phase 2 |
| Database (计划) | Supabase | Phase 3 |
| AI SDK | @google/genai | ^1.17.0 |
| Charts | Recharts | ^3.8.0 |
| Animations | motion | ^12.23.24 |

## 3. 目录规范
- `AI_INSTRUCTIONS.md`: 项目规则入口（宪章型文档，受保护）。
- `.agent/knowledge/`: 存放架构文档、PRD 等 Agent 高密度知识。
  - `architecture.md`: **系统架构全景图**（类型系统、组件、路由、配置、技术债务等）。
- `.agent/prompts/`: 存放项目专用 Prompt 模板。
- `.agent/skills/`: 本项目私有技能或同步自全局的专业技能库。
- `.agent/workflows/`: 工作流定义。
- `app/`: Next.js 页面（12 个路由，全部使用 Mock 数据）。
- `components/`: 可复用 UI 组件（9 个，其中 4 个 Phase 1 新增/提取）。
- `types/index.ts`: **统一类型定义**（40+ interfaces，Phase 1 建立）。
- `hooks/`: 自定义 React Hooks。
- `lib/`: 工具函数和 Mock 数据。
- `docs/`: 结构化参考文档（架构说明、设计规范），人类与 Agent 共用。

## 4. 关键规则
- **TypeScript 严格模式**: `next.config.ts` 中 `typescript.ignoreBuildErrors: false`。禁止使用 `any` 类型。
- **Build 必须通过**: 所有代码变更后必须跑通 `npm run build`。
- **类型归口管理**: 所有接口/类型定义统一在 `types/index.ts`。
- **组件复用**: Search、Modal、Notification 已提取为公共组件，禁止在页面内重复编写。
- **遵循全局 Git 提交规范**。

## 5. 技能使用
- 在涉及技术专项时，必须使用 `.agent/skills/`。
- 调用任何技能前，必须阅读其 `SKILL.md`。

## 6. Agent 工作流程（强制执行）
1. **开始工作前**：强制读取本文件 + `.agent/knowledge/architecture.md` + 获取此时执行的 `task.md`。
2. **架构与规划变更后**：任何涉及数据库选型、技术栈推翻、核心状态管理的调整讨论，**必须立刻同步写入更新 `architecture.md` 和 `implementation_plan.md`，以防信息流失！** 不允许口头讨论后不落盘文档！
3. **完成代码修改后**：确保 `npm run build` 和 `npx tsc --noEmit` 通过。
4. **阶段任务完结**：将该 Phase 解决的遗留 Bug （如 ESLint 配置、NPM 问题等）去技术债务列表中清除。

## 7. 已知技术债务（⚠️ 红线提醒）
- **双 ESLint 配置冲突**: `.eslintrc.json` + `eslint.config.mjs` 共存。`ignoreDuringBuilds` 暂设为 `true`。
- **Mock 数据内联**: 所有页面数据为硬编码，待 Phase 2 替换为 Zustand Store。
- **Node 版本**: v23.11.0，部分依赖未正式支持。

---
