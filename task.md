# Tennis App 全栈化 — Task Tracker

**Technical Strategy Overview**:
- State Contract: **Mock Service Layer (Enable Parallel Dev)**
- DB + Auth: **Supabase**
- React State: **Zustand (UI Only)**
- Native Mobile: **SwiftUI**
- Web Vision: **MediaPipe + Web Worker (已冻结)**
- iOS Vision: **Apple Vision + CoreML + Audio Sentinel（CV 代码暂在本仓库 `ios/ACE/CV/`）**
- CV Training: **独立 Git 仓库 `tennis-vision/training` (Python/PyTorch)**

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

## Phase 5: Native SwiftUI iOS App

### Phase 5a: Foundation ✅ completed
- [x] 5a.1 初始化 SwiftUI 项目 + SPM 配置 (`ios/ACE.xcodeproj` via XcodeGen)
- [x] 5a.2 MVVM 目录结构搭建 (`Models/Views/ViewModels/Services/Utils/`)
- [x] 5a.3 Supabase Swift SDK 集成 + 环境配置 (`SupabaseManager.swift`, `Config.swift`)
- [x] 5a.4 Auth: Sign In with Apple + Supabase Auth (`LoginView.swift`, `AuthViewModel.swift`)
- [x] 5a.5 Swift 类型契约对齐 `types/index.ts` (`Models/Types.swift` — 40+ Codable structs)
- [x] 5a.6 DataService 基础封装 Mock/Real 双模 (`DataService.swift`, `MockData.swift`)

### Phase 5b: UI Parity ✅ completed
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

### Phase 5d: Dead Button Audit & Fix ✅ completed
- [x] 5d.1 HomeFeedView: GO FOR SWING CTA → switchToRecordTab, Follow/AddFriend → state toggle, Share → ShareLink
- [x] 5d.2 HomeFeedView: Bell → Button + NotificationsSheet, Comment count → CommentsSheet
- [x] 5d.3 ActivityListView: Get Directions → MKMapItem.openInMaps, Join → toggle hasJoined
- [x] 5d.4 AnalysisView: Analyze past sessions → NavigationLink to DataCenterView
- [x] 5d.5 ProfileView SocialListModal: Unfollow/Remove/Follow back → Set toggle state
- [x] 5d.6 SubscriptionView: Update Payment → info alert, Cancel Plan → confirmation alert

### Phase 5 延后项 (已归入 Phase 7/8)
- **视频播放器**: VideoGallery/PhotoGallery 需 AVPlayer → Phase 7b
- **海报分享编辑器**: 复杂功能 → Phase 8c
- **通知导航 deep link**: VIEW_EVENT/VIEW_REPORT → Phase 8c
- **APNs token 存储**: registerTokenWithServer() → Phase 8c
- **AI 动态回复**: 固定 mock 回复 → Phase 8b

## Phase 6: Web CV Pipeline (MediaPipe + Web Worker) ✅ completed & frozen

> **已冻结** — Web 端 CV 管线不再变更。Web 使用 MediaPipe 33-landmark + 规则引擎，与 iOS CV 完全独立。

### Group A: 基建
- [x] 6.1 依赖安装 + Webpack Worker 配置 (`@mediapipe/tasks-vision`, `next.config.ts` workerChunkLoading)
- [x] 6.2 MediaPipe WASM + 模型文件托管 (`public/mediapipe/`, `scripts/copy-mediapipe-assets.sh`)
- [x] 6.3 CV 类型契约 (`types/index.ts` +80 行: NormalizedLandmark, PoseLandmarkIndex, CVWorkerMessage 等)
- [x] 6.4 Worker 骨架 + 消息协议 (`lib/cv/pose-worker.ts`, `lib/cv/worker-client.ts`, `lib/cv/constants.ts`)
- [x] 6.5 MediaPipe 初始化 (Worker 内 dynamic import + PoseLandmarker.createFromOptions)

### Group B: 核心管线逻辑 (MyTennis 迁移)
- [x] 6.6 PoseContext + EMA 平滑 (`lib/cv/pose-context.ts`, `lib/cv/pose-math.ts`)
- [x] 6.7 策略基础 + 正手检测 (`lib/cv/strategies/detection-strategy.ts`, `forehand.ts`)
- [x] 6.8 反手 + 发球 + 截击策略 (`backhand.ts`, `serve.ts`, `volley.ts` — 截击标记实验性)
- [x] 6.9 ActionRecognizer 并行竞争 + 500ms 冷却期 (`lib/cv/action-recognizer.ts`)

### Group C: 媒体管道
- [x] 6.10 Canvas Overlay 渲染 (`lib/cv/canvas-renderer.ts` — 骨骼连线 + 关节点 + 动作标签)
- [x] 6.11 摄像头管道 + usePoseDetection Hook (`lib/cv/camera-pipeline.ts`, `hooks/use-pose-detection.ts`)
- [x] 6.12 /record 页面重写 (实时摄像头 + 骨骼 overlay + 动作检测 badge + 模式选择器)

### Group D: 质量 + 持久化
- [x] 6.13 StrokeQualityScore 四维评分公式 (`lib/cv/stroke-quality.ts` — beta, 可调权重)
- [x] 6.14 Supabase 持久化 Service (`lib/services/cv-sessions.ts` — Mock/Real 双模式)
- [x] 6.15 Worker 集成 ActionRecognizer (端到端: ImageBitmap → landmarks + 动作检测)
- [x] 6.16 构建验证 (`npm run build` 零错误, `npx tsc --noEmit` 通过)

---

## Phase 7: iOS CV Pipeline — Apple Vision + CTR-GCN + Audio Sentinel

> **技术路线**: 完全独立于 Web CV (Phase 6)。采用 Apple Vision 17 COCO keypoints + CTR-GCN 深度学习 + 音频哨兵事件驱动。
> **代码位置**: `ios/ACE/CV/`（本仓库内，接口稳定后 Phase 7d 提取 SDK）
> **数据策略**: Phase 7a-7c 本地 SwiftData → Phase 7d 切换 Supabase
> **训练管线**: 独立仓库 `tennis-vision/training` (Python/PyTorch)

### Phase 7a: 基础管线 + 基线验证 ✅ completed (2026-04-07)
- [x] 7a.1 `ios/ACE/CV/` 目录结构搭建 (Pipeline/Audio/Vision/Classifier/Models)
- [x] 7a.2 CV 类型定义: `CV/Types/CVTypes.swift` 新增 StrokeEvent/StrokeType/CVSession/NormalizedKeypoint + SwiftData @Model（模块自包含，利于 7d SDK 提取）
- [x] 7a.3 VNDetectHumanBodyPoseRequest 骨骼提取 + 归一化 + 可视化 overlay
- [x] 7a.4 BiLSTM 基线 CoreML 模型集成 (5 类分类, StrokeClassifier 协议)
- [x] 7a.5 RecordingViewModel (TennisVisionDelegate) + CameraCaptureView 集成
- [x] 7a.6 SwiftData 本地持久化 (LocalCVSession, LocalStrokeRecord @Model)
- [x] 7a.7 Xcode Simulator build 通过 (BUILD SUCCEEDED), 真机延迟/精度待 7b 阶段持续验证

#### Phase 7a 完成审查记录 (2026-04-07)

**构建状态**: iOS Xcode build ✅ SUCCEEDED | Web 未受影响（Phase 7 仅修改 ios/ 目录）

**已交付能力**:
- 实时 CV 管线: 相机 → 骨骼提取 → 帧缓冲 → BiLSTM 分类 → SwiftData 持久化
- 离线视频分析: 相册选取 → AVAssetReader → 滑动窗口分类 → 持久化
- AVAssetWriter 视频录制 + 方向适配
- CoreML 自动降级: 模型加载失败 → MockStrokeClassifier + "DEMO MODE" UI 提示
- Session 摘要页 + AnalysisView 入口导航

**关键决策与设计亮点**:
1. StrokeClassifier 协议设计: 支持 Mock/BiLSTM/CTR-GCN 无缝替换
2. FrameBuffer actor 隔离: 线程安全的环形缓冲，consumeWindow() 用于实时，slideWindow(stride:) 用于离线
3. 坐标变换策略: 实时 (orientation:.right) vs 离线 (orientation:.up) 分别处理，x↔y swap 匹配训练数据
4. 帧率节流 frameStride=5: 30fps 相机 → 6fps 骨骼提取，匹配 BiLSTM 设计窗口
5. CVPersistenceManager 独立 ModelContainer: 与 CacheManager 的 SwiftData 隔离，利于 SDK 提取

**遗留风险 — 7b 阶段务必关注**:
- ⚠️ **坐标变换脆弱**: 实时/离线/横屏/竖屏四条变换路径，替换 CTR-GCN 时必须重新验证
- ⚠️ **暂停/恢复丢失视频片段**: pauseSession() 终止当前 AVAssetWriter，resumeSession() 开启新文件，仅保留最后一段
- ⚠️ **大视频内存压力**: UploadVideoView 通过 Data 加载整个视频到内存（备注了 500MB 限制），后续应改用 PHAsset 直接 URL
- ⚠️ **视频文件无清理机制**: Documents/cv_videos/ 累积无上限，7d 迁移 Supabase 时需设计清理策略
- ⚠️ **StrokeClassifier 协议注释不匹配**: 写的 45 frames (CTR-GCN)，实际 BiLSTM 用 20 frames，7b 替换时需同步修正

### Phase 7b: CTR-GCN + 音频哨兵 + 事件驱动管线 (~4 周, Vision Plan P2)
- [ ] 7b.1 CTR-GCN CoreML INT8 模型替换 BiLSTM (~1.5MB, 输入 1×3×45×17)
- [ ] 7b.2 音频哨兵: AVAudioEngine + MFCC + 1D-CNN CoreML (<1MB, 阈值 0.85)
- [ ] 7b.3 5 级异步管线: Audio → Buffer → Trajectory → Skeleton+Classify → UI
- [ ] 7b.4 假阳性三级防线: 5 类建模 + 双信号锁定 + 时序 Soft-NMS
- [ ] 7b.5 DataCenterView 本地 CV 数据图表 (Swift Charts: 击球类型/置信度)
- [ ] 7b.6 性能调优: 30fps + 2h 续航 ≤ 30% + Instruments profiling
- [ ] 7b.7 AVPlayer 视频回放 + 骨骼 overlay (Phase 5 延后项)

### Phase 7c: MAML 校准 + 生产就绪 (~4 周, Vision Plan P3)
- [ ] 7c.1 CalibrationView: 40 次标准击球引导 UI (各类 10 次 + 进度指示)
- [ ] 7c.2 MAML 个性化: 骨骼序列上传 → 服务端微调 → delta 模型下发 (<500KB)
- [ ] 7c.3 PlayerCVProfile 管理: 校准状态 + 模型版本 + 重置功能
- [ ] 7c.4 击球记录修正: 长按修改分类 + AnnotationFeedback 记录
- [ ] 7c.5 Session 训练报告: 各类占比/时间分布/连击记录
- [ ] 7c.6 App Store 更新: Info.plist 麦克风权限 + 隐私说明
- [ ] 7c.7 TestFlight build + Beta 测试 (5-10 名球员, 边缘案例覆盖)

### Phase 7d: 生产化切换 (~1 周, Phase 7 尾部)
- [ ] 7d.1 Supabase 建表: cv_sessions, stroke_records, player_cv_profiles, annotation_feedback + RLS
- [ ] 7d.2 DataService CV 扩展: createCVSession/endCVSession/batchUploadStrokes/getCVSessions
- [ ] 7d.3 SwiftData → Supabase 切换: 离线队列 + 网络恢复批量同步
- [ ] 7d.4 (可选) SDK 提取: `ios/ACE/CV/` → 独立 Swift Package
- [ ] 7d.5 (可选) 模型动态下载: Supabase Storage + 版本检查 + 本地缓存

## Phase 8: AI Intelligence Layer + Backend Integration

### Group A: AI 动态回复
- [ ] 8.1 AI Companion 接入 LLM API (Claude/Gemini) — 替换 mock 回复
- [ ] 8.2 对话上下文管理 + CV 训练数据 (stroke_records) 注入 RAG

### Group B: 通知 + Deep Link
- [ ] 8.3 通知导航 deep link 架构 (MainTabView 状态管理 + URL scheme)
- [ ] 8.4 APNs token → Supabase 存储 + 远程推送触发

### Group C: 高级功能
- [ ] 8.5 海报分享编辑器 (训练成绩海报生成 + 社交分享)
- [ ] 8.6 视频回放 AI Insights overlay (基于 CV stroke_records)
- [ ] 8.7 高光剪辑: stroke_records 评分排序 + AVAssetExportSession
- [ ] 8.8 自动匹配系统 (NTRP + CV 数据画像 + 加权评分)
