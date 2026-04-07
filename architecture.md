# Tennis App — System Architecture Document

> **Last Updated**: 2026-04-07 | **Phase**: 7a Complete ✅, Phase 7b Next | **Build Status**: ✅ Passing (iOS + Web)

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
| **iOS Cache** | SwiftData (@Model) | 离线缓存 |
| **iOS Health** | HealthKit | 运动数据同步 |
| **iOS Notifications** | APNs (UserNotifications) | 推送通知 |

**Phase 6 新增 (Web CV — 已完成并冻结):**
| Layer | Technology | Notes |
|-------|-----------|-------|
| **Web CV** | MediaPipe + Web Worker | 33-landmark, 规则引擎, 逐帧推理 |

**Phase 7 新增 (iOS CV — 进行中):**
| Layer | Technology | Notes |
|-------|-----------|-------|
| **骨骼提取** | VNDetectHumanBodyPoseRequest | 17 COCO keypoints, ANE 加速 |
| **事件触发** | Audio 1D-CNN 哨兵 + VNDetectTrajectoriesRequest | 音频触发 + 轨迹验证，事件驱动 |
| **动作分类** | CTR-GCN (CoreML INT8, ~1.5MB) | 5 类 Softmax（正手/反手/发球/截击/无效） |
| **个人适配** | MAML delta model (FP16, <500KB) | 40 次击球快速校准 |
| **自监督预训练** | AimCLR (独立训练仓库, PyTorch) | 减少 60% 标注量 |
| **本地持久化** | SwiftData (@Model) | 开发期本地存储，Phase 7d 切换 Supabase |

---

## 2. Project Structure

```
tennis-app-redesign/
├── CLAUDE.md                  # Agent 守则（编码规范 + 架构约束）
├── README.md                  # 项目说明
├── app/                       # Next.js App Router 页面
│   ├── layout.tsx             # 根布局（ThemeProvider + BottomNav + Sidebar）
│   ├── page.tsx               # 首页 — Social Feed
│   ├── globals.css            # 全局 CSS（Tailwind v4 @theme 变量）
│   ├── error.tsx              # 全局错误边界
│   ├── loading.tsx            # 路由加载骨架屏
│   ├── activity/              # 活动页
│   │   ├── page.tsx           # 活动列表 + Search/Messages 模态
│   │   └── create/page.tsx    # 创建活动表单
│   ├── analysis/page.tsx      # AI 分析入口
│   ├── data/                  # 数据中心
│   │   ├── page.tsx           # 训练数据概览 (RSC)
│   │   ├── this-week/page.tsx # 本周详细统计
│   │   └── report/[id]/page.tsx # 动态训练报告
│   ├── profile/               # 个人中心
│   │   ├── page.tsx           # 个人信息 + Social 模态
│   │   ├── media/page.tsx     # 媒体库 (RSC)
│   │   └── subscription/page.tsx # 订阅管理 (RSC)
│   ├── record/page.tsx        # 录制入口
│   └── upload/page.tsx        # 上传页
├── components/                # 可复用 UI 组件
│   ├── AICompanion.tsx, BottomNav.tsx, Sidebar.tsx, Modal.tsx
│   ├── SearchPanel.tsx, NotificationList.tsx, ErrorFallback.tsx
│   ├── PageTransition.tsx, MediaFeedCard.tsx, ThemeProvider.tsx
├── types/
│   ├── index.ts               # 统一类型定义（55+ interfaces）
│   └── database.ts            # Supabase DB 行类型（12 张表）
├── hooks/
│   ├── use-mobile.ts          # 移动端检测 Hook
│   └── use-async.ts           # 通用异步数据 Hook
├── lib/
│   ├── utils.ts               # 工具函数（cn()）
│   ├── stores/app-store.ts    # Zustand UI 状态
│   ├── supabase/              # Supabase 客户端封装
│   │   ├── client.ts, server.ts, middleware.ts
│   ├── services/              # Service Layer（Mock → Supabase 双模式）
│   │   ├── _helpers.ts, auth.ts, feed.ts, events.ts, sessions.ts
│   │   ├── gallery.ts, notifications.ts, user.ts, media.ts
│   │   ├── subscription.ts, ai.ts
│   └── cv/                    # Web CV 管线 (Phase 6, 已冻结)
├── middleware.ts              # Auth Middleware
├── next.config.ts, tsconfig.json, package.json
│
└── ios/                       # SwiftUI iOS 原生应用
    ├── project.yml            # XcodeGen 项目配置
    └── ACE/
        ├── ACEApp.swift       # App 入口 + AppDelegate
        ├── ContentView.swift  # 根视图（Auth 路由）
        ├── Info.plist         # 隐私描述
        ├── ACE.entitlements   # HealthKit + APNs
        ├── Models/
        │   └── Types.swift    # 40+ Codable 类型（对齐 types/index.ts）
        ├── Services/
        │   ├── DataService.swift, MockData.swift, SupabaseManager.swift
        │   ├── CacheManager.swift, CameraManager.swift
        │   ├── HealthKitManager.swift, NotificationManager.swift
        ├── Utils/
        │   ├── Config.swift, Navigation.swift, Theme.swift
        ├── ViewModels/
        │   ├── AuthViewModel.swift, FeedViewModel.swift
        │   ├── EventsViewModel.swift, DataViewModel.swift
        │   ├── ProfileViewModel.swift
        │   └── RecordingViewModel.swift   ⬅ Phase 7 新增 (TennisVisionDelegate)
        ├── Views/
        │   ├── MainTabView.swift
        │   ├── Auth/, Home/, Activity/, Data/, AI/, Profile/
        │   └── Analysis/
        │       ├── AnalysisView.swift
        │       └── CalibrationView.swift  ⬅ Phase 7c 新增 (MAML 校准)
        │
        └── CV/                ⬅ Phase 7 新增 — iOS CV 管线模块
            ├── Pipeline/      # 5 级异步管线调度 (DispatchQueue 隔离)
            ├── Audio/         # 音频哨兵 (AVAudioEngine + MFCC + CoreML)
            ├── Vision/        # VNDetectHumanBodyPoseRequest + VNDetectTrajectoriesRequest
            ├── Classifier/    # CTR-GCN CoreML 推理 + MAML delta 加载
            └── Models/        # .mlpackage 模型文件 (从训练仓库导入)
```

> **注意**: Python 训练管线（AimCLR/CTR-GCN/MAML/模型转换）在独立 Git 仓库 `tennis-vision/training`，不在本项目内。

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
│   ├── ReportInsight, TrainingReport, PostureMetrics, PostureReport
│   ├── WeeklyOverview, AIInsight
│   └── SocialUser, ActivityCalendarData
```

**Phase 7 新增 CV 类型** (iOS `CV/Types/CVTypes.swift` — 模块自包含，利于 7d SDK 提取)：

```
├── CV Types (Phase 7 新增)
│   ├── StrokeType — enum: forehand, backhand, serve, volley, invalid
│   ├── StrokeEvent — id, strokeType, confidence, timestamp, skeletonData?
│   ├── CVSession — id, userId, startedAt, endedAt, totalStrokes, mode, modelVersion
│   ├── PlayerCVProfile — userId, handedness, isCalibrated, calibrationStrokes, mamlModelVersion
│   ├── AnnotationFeedback — strokeId, originalType, correctedType, submittedAt
│   ├── CalibrationProgress — completedStrokes, requiredStrokes (40), perTypeCount
│   ├── NormalizedKeypoint — joint, x, y, confidence (17 COCO joints)
│   └── SessionSummary — duration, totalStrokes, strokeBreakdown, averageConfidence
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

**AI Companion 状态流**: `app/page.tsx` → `useAppStore().openAICompanion()` → `components/AICompanion.tsx` 监听 `isAICompanionOpen`

### Existing Components

| Component | File | 功能 |
|-----------|------|------|
| `PageTransition` | `components/PageTransition.tsx` | 页面入场动画（motion） |
| `BottomNav` | `components/BottomNav.tsx` | 底部导航栏（5 tab, `md:hidden`） |
| `Sidebar` | `components/Sidebar.tsx` | 桌面端侧边栏（`hidden md:flex`） |
| `AICompanion` | `components/AICompanion.tsx` | AI 聊天伴侣面板 |
| `MediaFeedCard` | `components/MediaFeedCard.tsx` | 媒体动态展示卡片 |
| `ThemeProvider` | `components/ThemeProvider.tsx` | next-themes 主题包装器 |

---

## 5. Routing Map

| Route | Page | 功能 | 渲染模式 | 状态 |
|-------|------|------|---------|------|
| `/login` | `app/login/page.tsx` | Google OAuth 登录 | CSR | ✅ Phase 3 |
| `/auth/callback` | `app/auth/callback/route.ts` | OAuth Code Exchange | Route Handler | ✅ Phase 3 |
| `/` | `app/page.tsx` | Social Feed 首页 | CSR (`use client`) | ✅ |
| `/activity` | `app/activity/page.tsx` | 活动列表 + 筛选/排序/模态 | CSR (`use client`) | ✅ |
| `/activity/create` | `app/activity/create/page.tsx` | 创建新活动表单 | CSR (`use client`) | ✅ |
| `/analysis` | `app/analysis/page.tsx` | AI 视频分析入口 | CSR (`use client`) | ✅ |
| `/data` | `app/data/page.tsx` | 训练数据概览 | **RSC** | ✅ |
| `/data/this-week` | `app/data/this-week/page.tsx` | 本周详细统计 | CSR (`use client`) | ✅ |
| `/data/report/[id]` | `app/data/report/[id]/page.tsx` | 动态训练报告 | CSR (`use client`) | ✅ |
| `/profile` | `app/profile/page.tsx` | 个人中心 | CSR (`use client`) | ✅ |
| `/profile/media` | `app/profile/media/page.tsx` | 媒体库 | **RSC** | ✅ |
| `/profile/subscription` | `app/profile/subscription/page.tsx` | 订阅管理 | **RSC** | ✅ |
| `/record` | `app/record/page.tsx` | 录制视频入口 | CSR (`use client`) | ✅ |
| `/upload` | `app/upload/page.tsx` | 视频上传 | CSR (`use client`) | ✅ |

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
# 默认（Mock 模式）
USE_MOCK=true  # 或不设置

# 切换到真实 Supabase
USE_MOCK=false
NEXT_PUBLIC_SUPABASE_URL=https://xxx.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=eyJhbGci...
SUPABASE_SERVICE_ROLE_KEY=eyJhbGci...
```

### 数据库表结构（12 张现有表 + 4 张 CV 表）

**现有表（Phase 3 建立）：**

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

**CV 表（Phase 7d 启用 — 算法验证通过后切换）：**

| 表名 | 用途 | RLS | 说明 |
|------|------|-----|------|
| `cv_sessions` | CV 录制 session | 本人读写 | id, user_id, started_at, ended_at, duration, venue, mode, total_strokes, model_version, device_model |
| `stroke_records` | 单次击球检测记录 | 本人读写 | id, session_id, user_id, timestamp, stroke_type, confidence, is_confirmed, skeleton_data (JSONB) |
| `player_cv_profiles` | 球员 CV 配置 + MAML 状态 | 本人读写 | id, user_id, handedness, is_calibrated, calibration_strokes, maml_model_version, last_calibration_at |
| `annotation_feedback` | 用户分类修正反馈 | 本人读写 | id, stroke_id, user_id, original_type, corrected_type, submitted_at |

> **数据策略**: Phase 7a-7c 算法测试阶段数据存 SwiftData 本地。Phase 7d 建表并切换到 Supabase，SwiftData 降级为离线缓存层。

### Server Actions

| Action | 文件 | 功能 |
|--------|------|------|
| `createEventAction` | `app/actions/events.ts` | 创建活动 + `revalidatePath('/activity')` |
| `joinEventAction` | `app/actions/events.ts` | 加入活动 + `revalidatePath('/activity')` |
| `signIn` | `lib/services/auth.ts` | Google OAuth 跳转 |
| `signOut` | `lib/services/auth.ts` | 登出 + 重定向 `/login` |

---

## 7. CV 子系统架构 (Phase 7)

### 7.1 仓库关系与职责边界

```
┌─────────────────────────────────────────┐
│  tennis-vision/training                 │ ← 独立 Git 仓库 (Python/PyTorch)
│                                         │
│  ├── data/          数据管线 + Label Studio 标注
│  ├── models/        AimCLR 预训练 + CTR-GCN + BiLSTM
│  ├── maml/          MAML 元学习 + 个人适配
│  ├── export/        PyTorch → ONNX → CoreML 转换
│  ├── audio/         音频哨兵 1D-CNN 训练
│  └── configs/       训练超参数配置
│                                         │
│  输出: .mlpackage 文件                   │
└──────────────┬──────────────────────────┘
               │ 手动拷贝 / CI 自动化
               ▼
┌─────────────────────────────────────────┐
│  ios/ACE/CV/                            │ ← 本仓库 (Phase 7 开发期)
│  (Swift, 独立模块边界)                    │
│                                         │
│  ├── Types/        CV 类型定义 (CVTypes.swift)
│  ├── Pipeline/     5 级异步管线调度       │
│  ├── Audio/        音频哨兵推理 (Phase 7b)│
│  ├── Vision/       骨骼提取 + 轨迹验证    │
│  ├── Classifier/   CTR-GCN + MAML 推理  │
│  ├── Persistence/  SwiftData 本地模型    │
│  └── Models/       .mlpackage 文件       │
│                                         │
│  → Phase 7d: 提取为独立 Swift Package    │
└──────────────┬──────────────────────────┘
               │ 模块内部接口调用
               ▼
┌─────────────────────────────────────────┐
│  ios/ACE/ (ACE App 消费端)               │
│                                         │
│  ├── ViewModels/RecordingViewModel.swift │    实现 TennisVisionDelegate
│  ├── Views/Analysis/CalibrationView.swift│    MAML 校准引导 UI
│  ├── Views/Data/DataCenterView.swift     │    CV 数据图表展示
│  └── Services/DataService.swift          │    CV 数据持久化
│                                         │
│  Phase 7a-7c: 数据存 SwiftData 本地      │
│  Phase 7d:    切换 Supabase 持久化       │
└──────────────┬──────────────────────────┘
               │ supabase-swift (Phase 7d)
               ▼
┌─────────────────────────────────────────┐
│  Supabase                               │
│  ├── cv_sessions                        │
│  ├── stroke_records                     │
│  ├── player_cv_profiles                 │
│  └── annotation_feedback                │
└─────────────────────────────────────────┘
```

### 7.2 两阶段数据策略

| 阶段 | 存储 | 原因 |
|------|------|------|
| **Phase 7a-7c（开发期）** | SwiftData 本地 (`@Model: LocalCVSession, LocalStrokeRecord`) | 算法测试频繁调试，不依赖网络，降低复杂度 |
| **Phase 7d（生产化）** | Supabase（建表 + DataService 切换）+ SwiftData 作离线缓存 | 算法验证通过后统一切换，SwiftData 降级为缓存层 |

### 7.3 模型部署管线

```
Python 训练 (独立仓库)
  → PyTorch .pth 权重
  → ONNX (opset 17) 导出
  → coremltools 5.x 转换 (compute_units=ALL)
  → INT8 量化 (linear_quantize_weights)
  → .mlpackage 文件
  → 拷贝到 ios/ACE/CV/Models/
  → Xcode 编译为 .mlmodelc
```

**CoreML 模型清单：**

| 模型 | 输入 | 输出 | 量化 | 大小 | ANE | 状态 |
|------|------|------|------|------|-----|------|
| `bilstm_stroke_int8.mlpackage` | Float32[1,20,51] (20帧×17关节×3通道) | Float32[1,5] (类别概率) | INT8 | ~169KB | 是 | ✅ Phase 7a 基线 |
| `audio_sentinel.mlpackage` | Float32[1,40] (MFCC) | Float32[1,2] (概率) | INT8 | <1MB | 是 | 🔲 Phase 7b |
| `ctrgcn_stroke.mlpackage` | Float32[1,3,45,17] (骨骼序列) | Float32[1,5] (类别概率) | INT8 | ~1.5MB | 是 | 🔲 Phase 7b 替换 BiLSTM |
| `maml_delta_{uid}.mlpackage` | 同上 (个性化权重) | Float32[1,5] | FP16 | <500KB | 是 | 🔲 Phase 7c |

### 7.4 Web CV vs iOS CV 技术对比

| 维度 | Web (Phase 6, 已冻结) | iOS (Phase 7) |
|------|----------------------|---------------|
| 骨骼引擎 | MediaPipe 33-landmark | Apple Vision 17 COCO |
| 分类方法 | 规则阈值策略 (环形缓存漏斗) | CTR-GCN 深度学习模型 |
| 触发机制 | 逐帧分析 (always-on) | 音频哨兵事件驱动 (低功耗) |
| 假阳性控制 | 冷却期 (500ms) | 三级防线 (5 类建模 + 音频/轨迹双信号 + Soft-NMS) |
| 个人适配 | 无 | MAML 元学习 (40 次击球校准) |
| 计算隔离 | Web Worker | 5 级 DispatchQueue |
| 功耗 | N/A (浏览器) | 2h 耗电 ≤ 30% (音频哨兵 <0.5%) |
| 数据目标 | Supabase | SwiftData 本地 → Supabase (Phase 7d) |
| 代码位置 | 本仓库 `lib/cv/` | 本仓库 `ios/ACE/CV/`，后续提取 SDK |

### 7.5 CV 模块内部接口设计

> 以下为开发期模块内部接口，非最终 SDK API。SDK 提取时（Phase 7d）可能调整。

```swift
// ── Core Session ──
public final class TennisVisionSession: ObservableObject {
    @Published public var state: SessionState
    @Published public var strokeCount: Int
    @Published public var lastStroke: StrokeEvent?

    public init(configuration: TennisVisionConfiguration)
    public func start() async throws
    public func stop() async -> SessionSummary
    public func startCalibration(delegate: CalibrationDelegate) async
}

public struct TennisVisionConfiguration {
    public var cameraPosition: AVCaptureDevice.Position   // .back
    public var enableAudioSentinel: Bool                   // true
    public var enableSkeletonOverlay: Bool                  // false
    public var confidenceThreshold: Float                   // 0.6
    public var personalModelURL: URL?                       // MAML delta
}

public enum SessionState {
    case idle, starting, active, paused, stopped, error(Error)
}

// ── Events ──
public struct StrokeEvent: Codable, Identifiable {
    public let id: UUID
    public let strokeType: StrokeType
    public let confidence: Float         // 0.0-1.0
    public let timestamp: Date
    public let skeletonSnapshot: SkeletonSnapshot?
}

public enum StrokeType: String, Codable, CaseIterable {
    case forehand, backhand, serve, volley, invalid
}

// ── Delegates ──
public protocol TennisVisionDelegate: AnyObject {
    func tennisVision(_ session: TennisVisionSession, didDetect event: StrokeEvent)
    func tennisVision(_ session: TennisVisionSession, didUpdateState state: SessionState)
    func tennisVision(_ session: TennisVisionSession, didUpdateSkeleton snapshot: SkeletonSnapshot)
}

public protocol CalibrationDelegate: AnyObject {
    func calibration(didProgress count: Int, of total: Int, currentType: StrokeType)
    func calibrationDidComplete(summary: CalibrationSummary)
    func calibrationDidFail(error: Error)
}

// ── Summary ──
public struct SessionSummary {
    public let duration: TimeInterval
    public let totalStrokes: Int
    public let strokeBreakdown: [StrokeType: Int]
    public let averageConfidence: Float
    public let strokes: [StrokeEvent]
}

// ── SwiftUI View ──
public struct TennisVisionCameraView: View {
    // Drop-in: camera preview + optional skeleton overlay
    public init(session: TennisVisionSession)
}
```

### 7.6 SDK 提取计划 (Phase 7d)

Phase 7 末期，当 CV 模块 API 稳定后：

1. 将 `ios/ACE/CV/` 提取为独立 Swift Package 仓库
2. 模型文件从 bundle 改为 Supabase Storage 动态下载（热更新，无需 App Store 审核）
3. ACE App 通过 SPM URL 依赖引入 SDK
4. SDK 只包含推理代码，不包含模型权重

> 此步骤为可选，视 API 稳定度决定是否在 Phase 7d 执行或推迟到 Phase 8。

### 7.7 iOS CV 5 级异步管线架构

```
Level 1 — 音频哨兵 (常驻, 低优先级后台队列)
  │  AVAudioEngine 16kHz 采样 → MFCC 特征 → 1D-CNN CoreML
  │  检测到击球声 → 发送 TriggerEvent(timestamp)
  ▼
Level 2 — 视频缓冲环 (常驻, 15fps 低功耗采集)
  │  AVCaptureSession 维护 2s 滑动缓存
  │  收到 TriggerEvent → 锁定当前 + 过去 1.5s 帧
  ▼
Level 3 — 轨迹验证 (触发后, 并发队列)
  │  VNDetectTrajectoriesRequest 检测球轨迹折返
  │  通过 → 继续; 未通过 → 丢弃, 重置
  ▼
Level 4 — 骨骼提取 + 分类 (验证通过, 高优先级队列)
  │  VNDetectHumanBodyPoseRequest → 归一化 → CTR-GCN CoreML
  │  输出: StrokeType + confidence + timestamp
  ▼
Level 5 — 结果写入 + UI 更新 (主队列)
  │  → SwiftData / Supabase 持久化
  │  → @Published 触发 SwiftUI 刷新
  │  → confidence < 0.6 标记「待确认」
```

### 7.8 Phase 7a 实际实现详情 (基线管线)

> Phase 7a 采用简化管线（无音频哨兵、无轨迹验证），专注验证端到端数据流。

**实际管线 (Phase 7a — 简化版):**

```
Camera (30fps, 720p) → CVCaptureSession
  │  AVCaptureVideoDataOutput → processingQueue
  ▼
SkeletonExtractor (每帧, nonisolated)
  │  VNDetectHumanBodyPoseRequest → 17 COCO RawKeypoints
  │  orientation: .right (实时相机) / .up (离线视频)
  ▼
Frame Stride (主线程, 每 5 帧处理 1 次 → 6fps 分类)
  │  坐标变换: x↔y swap + Y flip 匹配训练数据
  │  骨骼 overlay 每帧更新 (无节流, 保持视觉平滑)
  ▼
FrameBuffer (actor, 20 帧环形缓冲)
  │  实时: consumeWindow() 清空后重新积累
  │  离线: slideWindow(stride:5) 滑动覆盖
  ▼
CoreMLStrokeClassifier / MockStrokeClassifier
  │  BiLSTM: input [1,20,51] → softmax [1,5]
  │  置信度 > 0.5 且非 invalid → StrokeEvent
  │  冷却期 1.0s (实时) / 2.5s 去重 (离线)
  ▼
CVPersistenceManager (SwiftData @MainActor)
  │  LocalCVSession + LocalStrokeRecord
  │  视频文件: Documents/cv_videos/*.mp4
  ▼
UI 更新 (@Published → SwiftUI)
  │  CVRecordingView: 骨骼 overlay + 击球 badge + 计时器
  │  SessionSummarySheet: 击球统计 + 类型分布
```

**关键实现文件清单 (Phase 7a 新增):**

| 文件 | 行数 | 职责 |
|------|------|------|
| `CV/Types/CVTypes.swift` | 150 | 全部 CV 类型定义（模块自包含） |
| `CV/Pipeline/CVPipelineCoordinator.swift` | 355 | 管线编排 + 帧处理 + session 生命周期 |
| `CV/Pipeline/CVCaptureSession.swift` | 201 | AVCaptureSession + AVAssetWriter 录制 |
| `CV/Pipeline/FrameBuffer.swift` | 66 | actor 隔离环形缓冲 |
| `CV/Pipeline/OfflineVideoProcessor.swift` | 263 | AVAssetReader → 滑动窗口分析 |
| `CV/Vision/SkeletonExtractor.swift` | 120 | VNDetectHumanBodyPoseRequest 封装 |
| `CV/Vision/KeypointNormalizer.swift` | 75 | 髋关节中心化 + 骨骼长度归一化 (仅显示用) |
| `CV/Vision/SkeletonOverlayView.swift` | 114 | SwiftUI Canvas 骨骼渲染 |
| `CV/Classifier/StrokeClassifier.swift` | 18 | 分类器协议 |
| `CV/Classifier/CoreMLStrokeClassifier.swift` | 124 | BiLSTM CoreML 推理 |
| `CV/Classifier/MockStrokeClassifier.swift` | 45 | 随机分类占位 (降级用) |
| `CV/Persistence/CVPersistenceManager.swift` | 156 | SwiftData CRUD + 视频文件管理 |
| `CV/Persistence/LocalCVSession.swift` | 91 | @Model session |
| `CV/Persistence/LocalStrokeRecord.swift` | 50 | @Model stroke record |
| `CV/Models/bilstm_stroke_int8.mlpackage/` | — | INT8 量化 BiLSTM 模型 (~169KB) |
| `ViewModels/RecordingViewModel.swift` | 117 | TennisVisionDelegate MVVM 桥 |
| `Views/Analysis/CVRecordingView.swift` | 394 | 全屏录制 UI + 摘要页 |
| `Views/Analysis/UploadVideoView.swift` | 257 | 视频上传 + 离线分析 |

---

## 8. Build Configuration

### `next.config.ts` 关键配置
- `reactStrictMode: true` — 严格模式
- `typescript.ignoreBuildErrors: false` — **TypeScript 严格校验**
- `eslint.ignoreDuringBuilds: false` — **严格检查**
- `output: 'standalone'` — Docker 部署就绪
- `transpilePackages: ['motion']` — motion 库转译
- `images.remotePatterns` — 允许 `picsum.photos` 外部图片

### 已知技术债务
| 项目 | 说明 | 优先级 | 归属 |
|------|------|--------|------|
| Gemini 接入 | `getAIInsights()` 等 AI 函数当前仍返回 Mock，Phase 8 接入真实 LLM | P2 | Phase 8 |
| Node 版本警告 | Node v23.11.0 未被部分包支持 | P3 | — |
| CV 坐标变换脆弱 | 实时/离线/横屏/竖屏四条变换路径，x↔y swap 逻辑分散在 Coordinator + OfflineProcessor，替换 CTR-GCN 必须全路径重新验证 | **P0** | Phase 7b |
| 暂停恢复丢失视频 | pauseSession() 终止 AVAssetWriter，resumeSession() 新开文件，仅保留最后一段视频 | P2 | Phase 7b |
| 大视频内存压力 | UploadVideoView 通过 `Data` 全量加载视频到内存（标注 500MB 限制），应改用 PHAsset 直接 URL | P2 | Phase 7b |
| 视频文件无清理 | Documents/cv_videos/ 累积无上限，无自动清理机制 | P2 | Phase 7d |
| StrokeClassifier 注释偏差 | 协议注释写"45 frames"(CTR-GCN)，实际 BiLSTM 用 20 frames | P3 | Phase 7b 替换时修正 |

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
| **Phase 2** | Mock Contracts & UI State | ✅ 完成 | 11 个 Service 文件, useAsync Hook, Zustand store |
| **Phase 3** | Supabase & RSC | ✅ 完成 | Supabase SSR, Auth Middleware, Google OAuth, 3 个 RSC 页面 |
| **Phase 4** | Web 自适应架构 | ✅ 完成 | CSS-first 响应式布局，Sidebar + BottomNav |
| **Phase 5** | SwiftUI iOS 原生 | ✅ 完成 | 26 个 Swift 文件, MVVM, HealthKit + APNs + Camera |
| **Phase 6** | Web CV Pipeline | ✅ 完成 (冻结) | MediaPipe + Web Worker, 33-landmark, 规则引擎 |
| **Phase 7a** | iOS CV 基线管线 | ✅ 完成 | BiLSTM 基线 + Apple Vision 骨骼 + SwiftData + AVAssetWriter 录制 + 离线分析 |
| **Phase 7b-d** | iOS CV 生产化 | 🔨 下一步 | CTR-GCN 替换 + 音频哨兵 + MAML + Supabase 迁移 |
| **Phase 8** | AI Intelligence Layer | 🔲 待开始 | LLM 对话 + CV 数据洞察 + 高光剪辑 |
