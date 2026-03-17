# Tennis App — System Architecture Document

> **Last Updated**: 2026-03-17 | **Phase**: 1 Complete ✅ | **Build Status**: ✅ Passing

---

## 1. Tech Stack

| Layer | Technology | Version |
|-------|-----------|---------|
| **Framework** | Next.js (App Router) | ^15.4.9 |
| **Language** | TypeScript (strict) | 5.9.3 |
| **React** | React + React DOM | ^19.2.1 |
| **Styling** | Tailwind CSS v4 + PostCSS | 4.1.11 |
| **Icons** | lucide-react | ^0.553.0 |
| **Animations** | motion (Framer Motion) | ^12.23.24 |
| **Charts** | Recharts | ^3.8.0 |
| **Theme** | next-themes | ^0.4.6 |
| **AI SDK** | @google/genai | ^1.17.0 |
| **Forms** | @hookform/resolvers | ^5.2.1 |
| **CSS Utils** | clsx, tailwind-merge, class-variance-authority | latest |
| **Deploy** | Firebase Tools | ^15.0.0 |
| **Build Output** | `standalone` (Docker-ready) | — |

**Planned (Phase 2+):**
| Layer | Technology | Notes |
|-------|-----------|-------|
| **Database + Auth** | Supabase | Phase 2 |
| **State Management** | Zustand (仅作 UI 状态) | Phase 2 |
| **iOS Frontend** | SwiftUI | Phase 5 |
| **CV Algorithm** | MediaPipe (Web) / CoreML (iOS)| Phase 6 / Phase 7 |

---

## 2. Project Structure

```
tennis-app-redesign/
├── AI_INSTRUCTIONS.md          # Agent 红线规则（宪章型文档）
├── README.md                   # 项目说明
├── .agent/                     # Agent 知识库
│   ├── knowledge/              # 架构文档、PRD（本文件所在）
│   ├── prompts/                # Prompt 模板
│   ├── skills/                 # 专业技能库
│   └── workflows/              # 工作流定义
├── app/                        # Next.js App Router 页面
│   ├── layout.tsx              # 根布局（ThemeProvider + BottomNav）
│   ├── page.tsx                # 首页 — Social Feed
│   ├── globals.css             # 全局 CSS（Tailwind v4 @theme 变量）
│   ├── error.tsx               # 全局错误边界 ⬅ Phase 1 新增
│   ├── loading.tsx             # 路由加载骨架屏 ⬅ Phase 1 新增
│   ├── activity/               # 活动页
│   │   ├── page.tsx            # 活动列表 + Search/Messages 模态
│   │   └── create/page.tsx     # 创建活动表单
│   ├── analysis/page.tsx       # AI 分析入口
│   ├── data/                   # 数据中心
│   │   ├── page.tsx            # 训练数据概览
│   │   ├── this-week/page.tsx  # 本周详细统计（Recharts 图表）
│   │   └── report/[id]/page.tsx# 动态训练报告
│   ├── profile/                # 个人中心
│   │   ├── page.tsx            # 个人信息 + Social 模态
│   │   ├── media/page.tsx      # 媒体库
│   │   └── subscription/page.tsx# 订阅管理
│   ├── record/page.tsx         # 录制入口
│   └── upload/page.tsx         # 上传页
├── components/                 # 可复用 UI 组件
│   ├── AICompanion.tsx         # AI 聊天伴侣
│   ├── BottomNav.tsx           # 底部导航栏
│   ├── ErrorFallback.tsx       # 内联错误兜底组件 ⬅ Phase 1 新增
│   ├── MediaFeedCard.tsx       # 媒体动态卡片
│   ├── Modal.tsx               # 通用滑入模态 ⬅ Phase 1 提取
│   ├── NotificationList.tsx    # 消息通知列表 ⬅ Phase 1 提取
│   ├── PageTransition.tsx      # 页面过渡动画
│   ├── SearchPanel.tsx         # 搜索面板 ⬅ Phase 1 提取
│   └── ThemeProvider.tsx       # 主题提供者
├── types/
│   └── index.ts                # 统一类型定义（40+ interfaces）⬅ Phase 1 新增
├── hooks/
│   └── use-mobile.ts           # 移动端检测 Hook
├── lib/
│   ├── utils.ts                # 工具函数（cn()）
│   └── mockMediaFeed.ts        # Mock 媒体数据
├── next.config.ts              # Next.js 配置
├── tsconfig.json               # TypeScript 配置
├── postcss.config.mjs          # PostCSS 配置
├── eslint.config.mjs           # ESLint 9 flat config
├── .eslintrc.json              # ESLint legacy config（冲突，待清理）
└── package.json                # 依赖管理
```

---

## 3. Type System (`types/index.ts`)

Phase 1 建立了统一的类型系统，覆盖所有数据模型：

```
types/index.ts (339 行, 40+ 接口)
├── User & Auth
│   ├── User, UserProfile, UserStats, SocialRelation
│   └── SubscriptionPlan, SubscriptionStatus, SubscriptionTier, PaymentMethod
├── Social Feed
│   ├── FeedUser, FeedPost, SocialPost
├── Events / Activities
│   ├── EventType ('SINGLE'|'DOUBLES'|'TRAINING')
│   ├── EventStatus ('Active'|'Completed'|'Cancelled'|'Pending'|'Confirmed')
│   ├── TennisEvent, MyEvent, CreateEventFormData, EventOrganizer
│   └── SortOption, SortOptionConfig
├── Analysis & Gallery
│   ├── GalleryVideo, GalleryVideoGroup, GalleryPic, GalleryPicGroup
├── Sessions & Data
│   ├── SessionCardData, WeeklyChartDataPoint
│   ├── SwingSummaryItem, ServeDetailItem, RallyData
│   └── DataRangeConfig, DataRange
├── Media Feed
│   ├── PlayerInfo, MediaClip, MediaPhoto, MediaSession
├── AI Companion
│   ├── AIMessageRole, AIMessage, AIConversation
├── Notifications
│   ├── NotificationCategory, Notification
├── Map & Navigation
│   ├── MapModalData, ProfileModalType, ActivityModalType
│   └── ActiveVideo, NavItemProps, ActionItemProps
```

---

## 4. Component Architecture

### Shared Components (Phase 1 提取)

| Component | File | Props | Usage |
|-----------|------|-------|-------|
| `Modal` | `components/Modal.tsx` | `isOpen`, `onClose`, `title`, `children` | 通用滑入模态，`activity/` 和 `profile/` 共用 |
| `SearchPanel` | `components/SearchPanel.tsx` | `searchQuery`, `setSearchQuery`, `activeTab`, `setActiveTab`, `tabs` | 搜索输入 + Tab 过滤 |
| `NotificationList` | `components/NotificationList.tsx` | `activeCategory`, `setActiveCategory`, `notifications` | 消息分类 + 通知项 |
| `ErrorFallback` | `components/ErrorFallback.tsx` | `title?`, `message?`, `onRetry?` | 内联错误兜底 |

### Existing Components

| Component | File | 功能 |
|-----------|------|------|
| `PageTransition` | `components/PageTransition.tsx` | 页面入场动画（motion） |
| `BottomNav` | `components/BottomNav.tsx` | 底部导航栏（5 tab） |
| `AICompanion` | `components/AICompanion.tsx` | AI 聊天伴侣面板 |
| `MediaFeedCard` | `components/MediaFeedCard.tsx` | 媒体动态展示卡片 |
| `ThemeProvider` | `components/ThemeProvider.tsx` | next-themes 主题包装器 |

---

## 5. Routing Map

| Route | Page | 功能 | 状态 |
|-------|------|------|------|
| `/` | `app/page.tsx` | Social Feed 首页 | ✅ Mock |
| `/activity` | `app/activity/page.tsx` | 活动列表 + 筛选/排序/模态 | ✅ Mock |
| `/activity/create` | `app/activity/create/page.tsx` | 创建新活动表单 | ✅ Mock |
| `/analysis` | `app/analysis/page.tsx` | AI 视频分析入口 | ✅ Mock |
| `/data` | `app/data/page.tsx` | 训练数据概览 | ✅ Mock |
| `/data/this-week` | `app/data/this-week/page.tsx` | 本周详细统计 | ✅ Mock |
| `/data/report/[id]` | `app/data/report/[id]/page.tsx` | 动态训练报告 | ✅ Mock |
| `/profile` | `app/profile/page.tsx` | 个人中心 | ✅ Mock |
| `/profile/media` | `app/profile/media/page.tsx` | 媒体库 | ✅ Mock |
| `/profile/subscription` | `app/profile/subscription/page.tsx` | 订阅管理 | ✅ Mock |
| `/record` | `app/record/page.tsx` | 录制视频入口 | ✅ Mock |
| `/upload` | `app/upload/page.tsx` | 视频上传 | ✅ Mock |

---

## 6. Build Configuration

### `next.config.ts` 关键配置
- `reactStrictMode: true` — 严格模式
- `typescript.ignoreBuildErrors: false` — **TypeScript 严格校验**
- `eslint.ignoreDuringBuilds: false` — **严格检查 (Phase 1 已修复)**
- `output: 'standalone'` — Docker 部署就绪
- `transpilePackages: ['motion']` — motion 库转译
- `images.remotePatterns` — 允许 `picsum.photos` 外部图片

### 已知技术债务
| 项目 | 说明 | 优先级 |
|------|------|--------|
| Mock 数据内联 | 所有页面数据为硬编码 Mock，待 Phase 2/3 替换为真实的 Supabase RSC 获取 | P1 |
| Node 版本警告 | Node v23.11.0 未被 `superstatic` 和 `eslint-visitor-keys` 支持 | P3 |

---

## 7. Design System (CSS Variables)

项目使用 Tailwind v4 的 `@theme` 系统定义全局设计令牌（`app/globals.css`）。

核心配色遵循 **暗色主题 + 金棕色调** 设计风格：
- `--color-base`: 页面底色
- `--color-surface`: 卡片/面板色
- `--color-contrast`: 文本主色
- `--color-secondary`: 次要文本色
- `--color-accent`: 强调色（金棕色调）
- `--color-premium`: 高级会员色

---

## 8. Phase 进度总览

| Phase | 名称 | 状态 | 关键交付物 |
|-------|------|------|-----------|
| **Phase 1** | Code Quality Foundation | ✅ 完成 | TypeScript 契约、组件复用、错误边界、Build 验证通过 |
| **Phase 2** | Mock Contracts & UI State | 🔲 待开始 | 解耦前后端：Mock API 契约层, 统一异步取数闭环, Zustand (UI 状态) |
| **Phase 3** | Supabase & RSC (真数据切流) | 🔲 待开始 | 接入 Supabase Schema/Auth, 重构为 Server Components, Server Actions, Gemini 跑通 |
| **Phase 4** | Web 自适应架构完善 | 🔲 待开始 | 解限宽响应式布局与断点支持，桌面端功能闭环 |
| **Phase 5** | SwiftUI iOS 原生开发 | 🔲 待开始 | 独立 Xcode 项目，全新 SwiftUI UI 开发，复用同源 Supabase DB |
| **Phase 6** | 面向 Web 的 CV 分析 | 🔲 待开始 | 独立线程 Web Worker, 隔离跑 MediaPipe 姿态引擎 |
| **Phase 7** | 面向 iOS 的本地分析 | 🔲 待开始 | iOS Device 高性能原生 CV 算法端点 (Vision / CoreML) |
