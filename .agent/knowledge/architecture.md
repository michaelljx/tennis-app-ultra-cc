# Tennis App — System Architecture Document

> **Last Updated**: 2026-04-07 | **Phase**: 7a Complete ✅, 7b Next | **Build Status**: ✅ Passing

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

**Phase 2 新增:**
| Layer | Technology | Notes |
|-------|-----------|-------|
| **State Management** | Zustand ^5.0.5 (仅作 UI 状态) | ✅ Phase 2 完成 |

**Phase 3 新增:**
| Layer | Technology | Notes |
|-------|-----------|-------|
| **Database + Auth** | @supabase/supabase-js + @supabase/ssr | ✅ Phase 3 完成 |

**Phase 4 新增:**
| Layer | Technology | Notes |
|-------|-----------|-------|
| **Responsive Layout** | CSS-first Sidebar + BottomNav | ✅ Phase 4 完成 |

**Phase 5 新增 (iOS):**
| Layer | Technology | Notes |
|-------|-----------|-------|
| **iOS Framework** | SwiftUI (iOS 17+) | ✅ Phase 5 完成 |
| **iOS Backend** | supabase-swift | Mock/Real 双模式 |
| **iOS Charts** | Swift Charts | 训练数据可视化 |
| **iOS Cache** | SwiftData (@Model) | 离线缓存（已定义，待集成） |
| **iOS Health** | HealthKit | 运动数据同步 |
| **iOS Notifications** | APNs (UserNotifications) | 推送通知 |

**Phase 6 新增 (Web CV):**
| Layer | Technology | Notes |
|-------|-----------|-------|
| **CV Inference** | @mediapipe/tasks-vision (WASM + GPU) | ✅ Phase 6 完成 |
| **CV Runtime** | Web Worker (pose-worker.ts) | 离主线程推理 |
| **CV Rendering** | Canvas 2D overlay | 骨骼+关节实时渲染 |
| **CV Strategies** | Strategy Pattern (4 策略) | 从 MyTennis 迁移 |

**Phase 7a 新增 (iOS CV — 基线管线 ✅):**
| Layer | Technology | Notes |
|-------|-----------|-------|
| **骨骼提取** | VNDetectHumanBodyPoseRequest | 17 COCO keypoints, ANE 加速 |
| **分类模型** | BiLSTM CoreML INT8 (~169KB) | 基线, Phase 7b 替换为 CTR-GCN |
| **CV 持久化** | SwiftData (@Model) | LocalCVSession + LocalStrokeRecord |
| **视频录制** | AVAssetWriter | H.264, 720p, 方向自适应 |
| **离线分析** | OfflineVideoProcessor | AVAssetReader + 滑动窗口分类 |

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
│   ├── index.ts                # 统一类型定义（55+ interfaces）⬅ Phase 2 扩展
│   └── database.ts             # Supabase DB 行类型（12 张表）⬅ Phase 3 新增
├── hooks/
│   ├── use-mobile.ts           # 移动端检测 Hook
│   └── use-async.ts            # 通用异步数据 Hook ⬅ Phase 2 新增
├── lib/
│   ├── utils.ts                # 工具函数（cn()）
│   ├── stores/
│   │   └── app-store.ts        # Zustand UI 状态（AI Companion 开关）⬅ Phase 2 新增
│   ├── supabase/               # Supabase 客户端封装 ⬅ Phase 3 新增
│   │   ├── client.ts           # createBrowserClient()（客户端/RSC 兼容）
│   │   ├── server.ts           # createServerClient()（RSC / Server Actions 专用）
│   │   └── middleware.ts       # Middleware 专用客户端
│   └── services/               # Service Layer（Mock → Supabase 双模式）⬅ Phase 2 建立, Phase 3 切换
│       ├── _helpers.ts         # simulateNetwork() + isMockMode()
│       ├── auth.ts             # getCurrentUser(), signIn(), signOut() — 'use server'
│       ├── feed.ts             # getFollowingFeed(), getForYouFeed(), getAIHighlight()
│       ├── events.ts           # getEvents(), getMyInitiatedEvents(), createEvent(), joinEvent()
│       ├── sessions.ts         # getWeeklyOverview(), getRecentSessions(), getDataByRange(), getTrainingReport(), getPostureReport()
│       ├── gallery.ts          # getVideoGallery(), getPicGallery()
│       ├── notifications.ts    # getNotifications()
│       ├── user.ts             # getSocialUsers(), getUserPosts(), getActivityCalendar()
│       ├── media.ts            # getMediaSessions(), getMediaVideoUrl()
│       ├── subscription.ts     # getSubscription(), getProBenefits()
│       └── ai.ts               # getAIGreeting(), sendMessage()
├── middleware.ts               # Auth Middleware（Session 刷新 + 路由保护）⬅ Phase 3 新增
├── next.config.ts              # Next.js 配置
├── tsconfig.json               # TypeScript 配置
├── postcss.config.mjs          # PostCSS 配置
├── eslint.config.mjs           # ESLint 9 flat config
├── package.json                # 依赖管理
└── ios/                        # SwiftUI iOS 原生应用 ⬅ Phase 5 新增
    ├── project.yml             # XcodeGen 项目配置
    └── ACE/
        ├── ACEApp.swift        # App 入口 + AppDelegate
        ├── ContentView.swift   # 根视图（Auth 路由）
        ├── Info.plist          # 隐私描述（Camera/HealthKit/Notifications）
        ├── ACE.entitlements    # HealthKit + APNs entitlements
        ├── Models/
        │   └── Types.swift     # 40+ Codable 类型（对齐 types/index.ts）
        ├── Services/
        │   ├── DataService.swift      # 数据访问层（Mock/Supabase 双模式）
        │   ├── MockData.swift         # Mock 数据
        │   ├── SupabaseManager.swift  # Supabase 客户端封装
        │   ├── CacheManager.swift     # SwiftData 离线缓存（已定义，待集成）
        │   ├── CameraManager.swift    # AVFoundation 相机管理
        │   ├── HealthKitManager.swift # HealthKit 数据同步
        │   └── NotificationManager.swift # APNs 推送管理
        ├── Utils/
        │   ├── Config.swift    # 环境配置（Mock/Prod 切换）
        │   ├── Navigation.swift# 导航路由定义
        │   └── Theme.swift     # 设计令牌（对齐 Web 端 @theme）
        ├── ViewModels/         # MVVM ViewModel 层
        │   ├── AuthViewModel.swift
        │   ├── FeedViewModel.swift
        │   ├── EventsViewModel.swift
        │   ├── DataViewModel.swift
        │   └── ProfileViewModel.swift
        ├── ViewModels/
        │   └── RecordingViewModel.swift  # ⬅ Phase 7a: TennisVisionDelegate
        ├── Views/              # SwiftUI 视图层
        │   ├── MainTabView.swift      # 5-Tab 主导航
        │   ├── Auth/LoginView.swift
        │   ├── Home/HomeFeedView.swift
        │   ├── Activity/ActivityListView.swift
        │   ├── Activity/CreateActivityView.swift
        │   ├── Analysis/
        │   │   ├── AnalysisView.swift       # Record + Upload 入口
        │   │   ├── CVRecordingView.swift     # ⬅ Phase 7a: 全屏录制 + 骨骼 overlay
        │   │   └── UploadVideoView.swift     # ⬅ Phase 7a: 视频上传 + 离线分析
        │   ├── Data/DataCenterView.swift
        │   ├── AI/AICompanionView.swift
        │   └── Profile/ProfileView.swift
        └── CV/                 # ⬅ Phase 7a 新增 — iOS CV 管线模块
            ├── Types/CVTypes.swift           # CV 类型定义 (模块自包含)
            ├── Pipeline/
            │   ├── CVPipelineCoordinator.swift  # 管线编排
            │   ├── CVCaptureSession.swift       # AVCapture + AVAssetWriter
            │   ├── FrameBuffer.swift            # actor 环形缓冲
            │   └── OfflineVideoProcessor.swift  # 离线视频分析
            ├── Vision/
            │   ├── SkeletonExtractor.swift       # VN 骨骼提取
            │   ├── KeypointNormalizer.swift      # 归一化 (仅显示用)
            │   └── SkeletonOverlayView.swift     # Canvas 骨骼渲染
            ├── Classifier/
            │   ├── StrokeClassifier.swift        # 协议
            │   ├── CoreMLStrokeClassifier.swift  # BiLSTM 推理
            │   └── MockStrokeClassifier.swift    # 降级用
            ├── Persistence/
            │   ├── CVPersistenceManager.swift    # SwiftData CRUD
            │   ├── LocalCVSession.swift          # @Model
            │   └── LocalStrokeRecord.swift       # @Model
            └── Models/
                └── bilstm_stroke_int8.mlpackage/ # INT8 BiLSTM (~169KB)
```

---

## 3. Type System (`types/index.ts`)

Phase 1 建立了统一的类型系统，覆盖所有数据模型：

```
types/index.ts (439 行, 55+ 接口)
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
├── Phase 2 新增类型
│   ├── ReportMetrics, ReportPerformance, ShotDistributionItem, TimeSeriesPoint
│   ├── ReportInsight (iconType 字符串化，可序列化)
│   ├── TrainingReport, PostureMetrics, PostureReport
│   ├── WeeklyOverview, AIInsight
│   └── SocialUser, ActivityCalendarData
```

---

## 4. Component Architecture

### Shared Components (Phase 1 提取)

| Component | File | Props | Usage |
|-----------|------|-------|-------|
| `Modal` | `components/Modal.tsx` | `isOpen`, `onClose`, `title`, `children` | 通用滑入模态，`activity/` 和 `profile/` 共用 |
| `SearchPanel` | `components/SearchPanel.tsx` | `searchQuery`, `setSearchQuery`, `activeTab`, `setActiveTab`, `tabs` | 搜索输入 + Tab 过滤 |
| `NotificationList` | `components/NotificationList.tsx` | `activeCategory`, `setActiveCategory` | 消息分类 + 通知项（Phase 2: 内部走 useAsync） |
| `ErrorFallback` | `components/ErrorFallback.tsx` | `title?`, `message?`, `onRetry?` | 内联错误兜底 |

### Phase 2 数据流模式

所有页面统一数据加载模式：
```typescript
// 1. 在 service 中封装数据
export async function getXxx(): Promise<T> {
  return simulateNetwork(mockData);  // 200-600ms 延迟
}

// 2. 在组件中消费
const { data, loading } = useAsync(useCallback(() => getXxx(), []));

// 3. Loading 状态
if (loading) return <div className="animate-pulse bg-surface rounded h-20" />;
```

**AI Companion 状态流**: `app/page.tsx` → `useAppStore().openAICompanion()` → `components/AICompanion.tsx` 监听 `isAICompanionOpen`（已消除旧的 `window.dispatchEvent` 反模式）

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

| Route | Page | 功能 | 渲染模式 | 状态 |
|-------|------|------|---------|------|
| `/login` | `app/login/page.tsx` | Google OAuth 登录 | CSR | ✅ Phase 3 新增 |
| `/auth/callback` | `app/auth/callback/route.ts` | OAuth Code Exchange | Route Handler | ✅ Phase 3 新增 |
| `/` | `app/page.tsx` | Social Feed 首页 | CSR (`use client`) | ✅ Supabase Ready |
| `/activity` | `app/activity/page.tsx` | 活动列表 + 筛选/排序/模态 | CSR (`use client`) | ✅ Supabase Ready |
| `/activity/create` | `app/activity/create/page.tsx` | 创建新活动表单 | CSR (`use client`) | ✅ Supabase Ready |
| `/analysis` | `app/analysis/page.tsx` | AI 视频分析入口 | CSR (`use client`) | ✅ Supabase Ready |
| `/data` | `app/data/page.tsx` | 训练数据概览 | **RSC** ⬅ Phase 3 转换 | ✅ Supabase Ready |
| `/data/this-week` | `app/data/this-week/page.tsx` | 本周详细统计 | CSR (`use client`) | ✅ Supabase Ready |
| `/data/report/[id]` | `app/data/report/[id]/page.tsx` | 动态训练报告 | CSR (`use client`) | ✅ Supabase Ready |
| `/profile` | `app/profile/page.tsx` | 个人中心 | CSR (`use client`) | ✅ Supabase Ready |
| `/profile/media` | `app/profile/media/page.tsx` | 媒体库 | **RSC** ⬅ Phase 3 转换 | ✅ Supabase Ready |
| `/profile/subscription` | `app/profile/subscription/page.tsx` | 订阅管理 | **RSC** ⬅ Phase 3 转换 | ✅ Supabase Ready |
| `/record` | `app/record/page.tsx` | 录制视频入口 | CSR (`use client`) | ✅ Phase 2 |
| `/upload` | `app/upload/page.tsx` | 视频上传 | CSR (`use client`) | ✅ Phase 2 |

---

## 6. Supabase Architecture (Phase 3)

### 客户端选择策略

| 上下文 | 使用客户端 | 原因 |
|--------|-----------|------|
| RSC / Server Action | `lib/supabase/server.ts` | 读取 `cookies()` 获取 Session |
| `'use client'` 页面 | `lib/supabase/client.ts` | 无需 `next/headers`，浏览器兼容 |
| Middleware | `lib/supabase/middleware.ts` | NextRequest 专用 Cookie 处理 |

### Mock/Real 切换

```bash
# 默认（Mock 模式，Phase 2 行为不变）
USE_MOCK=true  # 或不设置

# 切换到真实 Supabase
USE_MOCK=false
NEXT_PUBLIC_SUPABASE_URL=https://xxx.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=eyJhbGci...
SUPABASE_SERVICE_ROLE_KEY=eyJhbGci...
```

### 数据库表结构（12 张表）

| 表名 | 用途 | RLS |
|------|------|-----|
| `users` | 用户基础信息（Profile） | 本人读写，他人只读 |
| `posts` | 社交动态 | 登录用户创建，公开可读 |
| `events` | 网球活动 | 创建者可编辑，登录用户可读 |
| `event_participants` | 活动参与关系 | 双方可读，发起方可写 |
| `training_sessions` | 训练记录 | 本人读写 |
| `session_metrics` | 训练指标数据 | 本人读写 |
| `media_sessions` | 媒体记录 | 本人读写 |
| `media_clips` | 视频片段 | 本人读写 |
| `media_photos` | 照片 | 本人读写 |
| `notifications` | 通知 | 本人读写 |
| `subscriptions` | 订阅信息 | 本人读写 |
| `social_relations` | 关注/好友关系 | 双方可读，发起方可写 |

### Server Actions

| Action | 文件 | 功能 |
|--------|------|------|
| `createEventAction` | `app/actions/events.ts` | 创建活动 + `revalidatePath('/activity')` |
| `joinEventAction` | `app/actions/events.ts` | 加入活动 + `revalidatePath('/activity')` |
| `signIn` | `lib/services/auth.ts` | Google OAuth 跳转 |
| `signOut` | `lib/services/auth.ts` | 登出 + 重定向 `/login` |

---

## 8. Build Configuration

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
| 混合 Client/Server 服务调用 | `sessions.ts` / `media.ts` 因部分页面未完成 RSC 转换而使用浏览器客户端，待 Phase 4 RSC 完整化 | P2 |
| Gemini 接入 | `getAIInsights()` 等 AI 函数当前仍返回 Mock，Phase 3.6 接入真实 Gemini 推理 | P2 |
| 活动详情 RSC | `/data/this-week` 和 `/data/report/[id]` 页面仍为 CSR，可在 Phase 4 统一迁移 | P3 |
| Node 版本警告 | Node v23.11.0 未被 `superstatic` 和 `eslint-visitor-keys` 支持 | P3 |

---

## 9. Design System (CSS Variables)

项目使用 Tailwind v4 的 `@theme` 系统定义全局设计令牌（`app/globals.css`）。

核心配色遵循 **暗色主题 + 金棕色调** 设计风格：
- `--color-base`: 页面底色
- `--color-surface`: 卡片/面板色
- `--color-contrast`: 文本主色
- `--color-secondary`: 次要文本色
- `--color-accent`: 强调色（金棕色调）
- `--color-premium`: 高级会员色

---

## 10. Phase 进度总览

| Phase | 名称 | 状态 | 关键交付物 |
|-------|------|------|-----------|
| **Phase 1** | Code Quality Foundation | ✅ 完成 | TypeScript 契约、组件复用、错误边界、Build 验证通过 |
| **Phase 2** | Mock Contracts & UI State | ✅ 完成 | 11 个 Service 文件, useAsync Hook, Zustand store, 所有页面异步化, window event 反模式消除 |
| **Phase 3** | Supabase & RSC (真数据切流) | ✅ 完成 | Supabase SSR 客户端封装, Auth Middleware, Google OAuth, 11 个 Service Mock→Supabase 切换, 3 个 RSC 页面, Server Actions |
| **Phase 4** | Web 自适应架构完善 | ✅ 完成 | CSS-first 响应式布局，Sidebar + BottomNav 双模式，md: 断点全覆盖 |
| **Phase 5** | SwiftUI iOS 原生开发 | ✅ 完成 | 26 个 Swift 文件, MVVM 架构, 40+ Codable 类型, HealthKit + APNs + Camera 集成 |
| **Phase 6** | 面向 Web 的 CV 分析 | 🔲 待开始 | 独立线程 Web Worker, 隔离跑 MediaPipe 姿态引擎 |
| **Phase 7** | 面向 iOS 的本地分析 | 🔲 待开始 | iOS Device 高性能原生 CV 算法端点 (Vision / CoreML) |
