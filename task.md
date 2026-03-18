# Tennis App 全栈化 — Task Tracker

**Technical Strategy Overview**:
- State Contract: **Mock Service Layer (Enable Parallel Dev)**
- DB + Auth: **Supabase**
- React State: **Zustand (UI Only)**
- Native Mobile: **SwiftUI**
- Web Vision: **MediaPipe + Web Worker**
- iOS Vision: **Vision / CoreML**

---

## Phase 1: Code Quality Foundation ✅ completed
- [x] 1.1 TypeScript Type System coverage (`types/index.ts`)
- [x] 1.2 Remove `any` types across components
- [x] 1.3 Error Boundary & Suspense Loaders
- [x] 1.4 Centralize reusable components (Modal, Search, Notifications)
- [x] 1.5 ESLint config conflict resolved
- [x] 1.6 Production Build verified

## Phase 2: Mock Contracts & UI State (Frontend/Backend Decoupling) ✅ completed
- [x] 2.1 Zustand `app-store.ts` defined for high-level UI states (AI Companion open/close)
- [x] 2.2 Create `lib/services/` structured endpoints (Mock API Layer with fake latency)
- [x] 2.3 Strip all hardcoded mock arrays from Page standard components
- [x] 2.4 Wire UI lists to call Mock `lib/services/` via async fetchers with proper Suspense/Loading handling
- [x] 2.5 Ensure the whole App flows end-to-end flawlessly using Mock Service endpoints
- [ ] **BACKEND HANDOFF**: Backend developer utilizes `types/index.ts` and `lib/services` to start configuring real Supabase Tables & Endpoints in parallel

## Phase 3: Supabase Integration & RSC Refactor (The "Switch") ✅ completed
- [x] 3.1 Next.js Supabase SSR Client & Auth Middleware implemented
- [x] 3.2 Types syncing from Supabase generated schemas (`types/database.ts`)
- [x] 3.3 Replace Mock Service logic with real Supabase Queries underneath (all 11 services)
- [x] 3.4 Move high-order pages to React Server Components fetching DB data natively
- [x] 3.5 Use Next.js Server Actions for forms/mutations + `revalidatePath` UI sync
- [ ] 3.6 Gemini real inference integration

## Phase 4: Web Responsive Architecture ✅ completed
- [x] 4.1 Remove hard `max-w-md` mobile container constraints in Layout
  - [x] 4.1.1 新建 `lib/constants/navigation.ts` 共享导航配置（NAV_ITEMS）
  - [x] 4.1.2 新建 `components/Sidebar.tsx` 桌面端左侧导航栏（hidden md:flex）
  - [x] 4.1.3 修改 `components/BottomNav.tsx` 添加 `md:hidden` + 复用 NAV_ITEMS
  - [x] 4.1.4 修改 `app/layout.tsx` 解除 max-w-md，添加 Sidebar + 响应式偏移
- [x] 4.2 Build adaptive desktop Sidebar / Navigation strategy
  - [x] 4.2.1 修复所有页面 `pb-24` → `pb-24 md:pb-8`（11 处机械替换）
  - [x] 4.2.2 修改 `components/AICompanion.tsx` 桌面端右侧滑入面板
  - [x] 4.2.3 数据页面网格列数响应式升级（analysis, data, this-week, report）
  - [x] 4.2.4 修复固定定位底部栏偏移（activity/create）
- [x] 4.3 Build verification & E2E Responsive UI check
  - [x] 4.3.1 `npm run build` 构建验证通过
  - [x] 4.3.2 手动断点验证：375px / 768px / 1024px / 1440px
  - [x] 4.3.3 暗色/亮色主题双模验证

**⚠️ 风险验收清单**:
- [x] R1: `activity/create` 底部固定提交栏在桌面端需 `md:ml-60` 偏移，否则被 Sidebar 遮挡
- [x] R2: `AICompanion` 动画双轴切换（`translate-y` mobile / `translate-x` desktop）需无闪烁
- [x] R3: `layout.tsx` 是 Server Component，引入 `'use client'` Sidebar 组件不会破坏 RSC 边界（Next.js 允许）
- [x] R4: 移动端布局零回归——`max-w-md mx-auto` 在 mobile 断点完整保留

## Phase 5: Native SwiftUI iOS App

### Phase 5a: Foundation ✅ completed
- [x] 5a.1 初始化 SwiftUI 项目 + SPM 配置 (`ios/ACE.xcodeproj` via XcodeGen)
- [x] 5a.2 MVVM 目录结构搭建 (`Models/Views/ViewModels/Services/Utils/`)
- [x] 5a.3 Supabase Swift SDK 集成 + 环境配置 (`SupabaseManager.swift`, `Config.swift`)
- [x] 5a.4 Auth: Sign In with Apple + Supabase Auth (`LoginView.swift`, `AuthViewModel.swift`)
- [x] 5a.5 Swift 类型契约对齐 `types/index.ts` (`Models/Types.swift` — 40+ Codable structs)
- [x] 5a.6 DataService 基础封装 Mock/Real 双模 (`DataService.swift`, `MockData.swift`)

### Phase 5b: UI Parity
- [x] 5b.1 设计系统：暗色金棕 SwiftUI 主题 (`Utils/Theme.swift` — Color/Font extensions)
- [x] 5b.2 TabView 5-tab 导航架构 (`MainTabView.swift`, `Utils/Navigation.swift`)
- [x] 5b.3 首页 Social Feed (`HomeFeedView.swift` — 列表/点赞/下拉刷新)
- [x] 5b.4 活动列表 + 创建活动 (`ActivityListView.swift`, `CreateActivityView.swift`)
- [x] 5b.5 数据中心 Swift Charts (`DataCenterView.swift` — 周数据图表 + 训练报告)
- [x] 5b.6 个人中心 (`ProfileView.swift` — 个人信息/统计/订阅管理)
- [x] 5b.7 AI Companion 聊天面板 Mock (`AICompanionView.swift` — 聊天 UI + Mock 回复)

### Phase 5c: Native Integration ✅ completed
- [x] 5c.1 APNs 推送配置 + 远程通知 (`NotificationManager.swift`, `AppDelegate`, `UIBackgroundModes`)
- [x] 5c.2 HealthKit 心率/卡路里读取 (`HealthKitManager.swift`, `HealthKitCard` in DataCenter)
- [x] 5c.3 相册/相机权限 + 原生拍摄入口 (`CameraManager.swift`, `CameraCaptureView`)
- [x] 5c.4 离线缓存策略 SwiftData (`CacheManager.swift` — 4 @Model types + read/write/clear)
- [x] 5c.5 App Store 审核准备 (`Info.plist` 5 项 NS*UsageDescription + entitlements + background modes)

## Phase 6: Web Computer Vision (MediaPipe)
- [ ] 6.1 Set up Web Workers for computation offloading
- [ ] 6.2 Integrate MediaPipe logic inside Worker boundaries
- [ ] 6.3 Canvas overlay connection from Video/Camera streams

## Phase 7: iOS Native Computer Vision (CoreML)
- [ ] 7.1 Tap into iOS Vision framework / CoreML
- [ ] 7.2 Native AVFoundation video feed interception
- [ ] 7.3 Real-time posture rendering on iOS Canvas/Overlay
