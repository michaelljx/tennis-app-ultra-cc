# tennis-app-redesign

一个基于 AI 辅助开发的网球运动社交 App，目标平台为 iOS + Web。

## 技术栈

- **Frontend**: Next.js 15 (App Router) + React 19 + TypeScript 5.9
- **Styling**: Tailwind CSS v4 (暗色金棕色调主题)
- **Charts**: Recharts | **Animations**: motion | **Icons**: lucide-react
- **AI**: @google/genai | **Deploy**: Firebase
- **Database (计划)**: Supabase | **iOS (计划)**: SwiftUI | **CV (计划)**: MediaPipe

## 快速开始

```bash
npm install
npm run dev     # 开发服务器
npm run build   # 生产构建
```

## 项目进度

- [x] **Phase 1**: 代码质量基础 — TypeScript 严格模式、组件复用、错误边界
- [ ] **Phase 2**: 数据层架构 — Zustand stores, service layer, data hooks
- [ ] **Phase 3-7**: API 路由、Supabase、SwiftUI、Web、MediaPipe

## 文档索引

| 文档 | 路径 | 说明 |
|------|------|------|
| AI 指引 | [AI_INSTRUCTIONS.md](./AI_INSTRUCTIONS.md) | Agent 红线规则 |
| 系统架构 | [architecture.md](./.agent/knowledge/architecture.md) | 完整技术架构全景图 |
