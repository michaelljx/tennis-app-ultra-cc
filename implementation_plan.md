# Tennis App 全栈化完整实施计划 (v4 最终架构版)

> **核心架构原则**: 
> 1. **前后端并行开发**: 通过抽象 Service Layer 和 TypeScript 接口建立「Mock 契约」，前端无需等待真实后端接口即可跑通全链路 UI 与 Server Actions。
> 2. **数据流降级**: Zustand 仅管理纯前端 UI 交互状态，所有业务数据流由 Supabase + Next.js Server Components (RSC) 接管。
> 3. **端侧分离能力**: Web 端与 iOS 端共享同源的 Supabase 数据库与 API 契约，但在 UI 层和 CV 算法层（MediaPipe vs CoreML）进行彻底的平台定制优化。

---

## ✅ Phase 1: Code Quality Foundation (代码质量基础 — 已完成)

**目标**: 在不改变现有 UI 布局的前提下，通过消除技术债务建立坚实的开发地基。

### 1. 统一的 TypeScript 契约 (Type Contracts)
- [x] 在 `types/index.ts` 建立超过 40 个核心接口（`User`, `TennisEvent`, `SessionCardData` 等）。
- [x] 全局清零核心组件中的 `any` 隐式断言类型。
- **价值**: 这是后续前后端分离联调的唯一依据。

### 2. 组件高阶提取 (Component Abstraction)
- [x] 提取跨页面的通用逻辑：`Modal.tsx`（底层遮罩控制）、`SearchPanel.tsx`（搜索输入与过滤）、`NotificationList.tsx`（消息中心）。
- **价值**: 为后续接轨真实数据源扫清了散落各处的重复 UI 代码。

### 3. 应用健壮性边界 (Error Boundaries & Suspense)
- [x] 建立路由级别的 `error.tsx` 错误捕获屏障。
- [x] 预留 `loading.tsx` 以便为将来的非阻塞异步数据拉取 (Suspense) 做准备。
- [x] 解决底层的包依赖冲突，确保 `npm run build` 和 `npx tsc --noEmit` 可稳定通过 CI。

---

## 🏗️ Phase 2: Mock 契约层与 UI 状态基建 (API Contracts & UI State)

**目标**: 这是实现前后端分离与并行的**最关键节点**。前端将构建一个“以假乱真”的 API 层，完成所有交互串联，而后端只需按契约实现同样的接口即可，后续一键切换。

### 1. 纯 UI 状态池 (Zustand 降级应用)
由于真实业务数据将交由 Server Components 处理，Zustand 在此项目中只负责全局的纯 UI 交互共享。
- 构建 `lib/stores/app-store.ts` 管理客户端层面的高频 UI 标量（如当前激活的全局弹窗状态、侧边栏开合状态、主题倾向）。
- 绝不使用 Zustand 存储从数据库查出来的列表态数据。

### 2. Mock Service 层 (API Contract)
将散落在各个 UI 组件内部（如 `activity/page.tsx`）的硬编码 mock 数据完全抽离，建立严格的 Service 层。
创建 `lib/services/` 目录，封装带有模拟网络延迟 (`setTimeout`) 的异步函数，强制返回定义在 `types/index.ts` 的准确结构：
- `lib/services/events.ts`: `fetchEvents()`, `joinEvent()`, `createEvent()`
- `lib/services/auth.ts`: 模拟登录态下发 JWT Token。
- `lib/services/sessions.ts`: 拉取结构化的训练聚合数据。
- `lib/services/user.ts`: 个人积分、拉力最高记录聚合层。

### 3. 前端组件接管 (UI Component Binding)
- 将所有客户端的数据源切换到异步调用 `lib/services`。
- 处理 Loading Spinner 的转圈状态与 Error 的抛出（为 Phase 3 转 RSC 和 Server Actions 做铺垫）。
- **验收标准**: 前端在无真实后端的情况下，可以模拟出“发表帖子会转圈一秒后成功显示列表前端+1”的完整闭环体验。

---

## 🗄️ Phase 3: 真实服务端接入与 RSC 重构 (Server Actions & Supabase)

**目标**: 按下从 Mock 到 Real DB 的切换开关，并全面发挥 Next.js 15 的服务端优势。

### 1. Supabase 数据库直连
- **建库准备**: 后端依据前述的 API Contracts，在 Supabase 配置对应的数据表结构与 RLS (Row Level Security) 防护机制。
- **Auth 闭环**: 接通 Google Provider 和 Apple Sign-In，实现 Next.js Middleware 边缘拦截未登录访问。
- **SSR Client 封装**: 创建能穿越 RSC 层级的无缝鉴权客户端实例。

### 2. 拥抱 React Server Components (RSC)
- 移除展示型大数据页面（首页 Feed 流、Activity 列表）顶部的 `'use client'` 声明，将其转换为异步的服务端组件 (`async function Page()`)。
- 直接在组件服务器端 `await supabase.from(...)` 以绝对零延迟抓发页面内容HTML，大幅降低前端首屏 JavaScript 包体积。

### 3. Server Actions 获取数据表单闭环
- 创建 `app/actions/`，将前端的数据变更提交（加入活动、创建活动、发布动态）变为对 Server Actions 的隐式请求。
- Action 内查权改库后调用 `revalidatePath` 触发服务器原生 UI 刷新，彻底告别旧时代的 CRUD。

### 4. 真实 AI 对话通道
- 根据真实的业务设定在 `/api/ai/chat/route.ts` 或 Server Actions 内连接 `@google/genai` API。
- 对接前端已有大框架，使用 Streaming 返回真实的网球点评文本指导。

---

## 🖥️ Phase 4: Web 端宽屏自适应架构 (Responsive Architecture)

**目标**: 解锁现有可能局限于 iPhone 尺寸宽幅的视觉束缚，把 Web 做成一款功能对等体面的全栈桌面应用体验。

### 1. 解限容器与侧栏分发
- 在 `app/layout.tsx` 完全重写容器逻辑。在 `md:` 平板及桌面级断点，将现在的底部 BottomNav 翻转并固定为左侧边导航栏 (Sidebar)。
- 右侧主应用区使用响应式流体栅栏，展示更具宽幅张力的数据分析大盘并自适应排布视频图库的呈现密度。

### 2. Web 端全功能畅通保障
- 对准诸如 Record（录制）与 Upload（上传）这些关键路由节点的桌面端交互容错，为拖拽上传 (`Drag & Drop`) 增加适配桌面端的特化方案。

---

## 🍎 Phase 5: 原生 iOS 体系搭建 (SwiftUI & Native OS)

**目标**: 以原生苹果应用之势占据移动端最高性能与交互体验点位，利用已有技术资产复刻。

### 5a: 项目初始化与基础设施 ✅ completed
- XcodeGen + SPM 管理的独立 SwiftUI 项目 (`ios/ACE.xcodeproj`)
- MVVM 架构：`Models/Views/ViewModels/Services/Utils/`
- `supabase-swift` SDK 集成，Mock/Real 双模 DataService
- Sign In with Apple + Supabase Auth 登录流
- 40+ Codable struct 对齐 `types/index.ts` 类型契约

### 5b: 核心页面 UI 开发 ✅ completed
- 暗色金棕设计系统（Color/Font extensions 对齐 CSS @theme tokens）
- 5-Tab 导航架构（Home/Events/Analyze/Data/My）
- 首页 Social Feed（滚动/点赞/下拉刷新）
- 活动列表 + 创建活动表单
- 数据中心（Swift Charts 周数据图表）
- 个人中心（信息/统计/订阅管理）
- AI Companion 聊天面板（Mock 回复 + 动画）

### 5c: 原生能力集成 ✅ completed
- APNs 推送配置 + AppDelegate + 远程通知 (background mode)
- HealthKit 心率/卡路里/活动时间读取 + HealthKitCard 实时展示
- 相册/相机权限 + 原生拍摄入口 (AVCaptureSession + PhotosUI)
- 离线缓存策略 SwiftData (4 个 @Model: Session/Event/Feed/Chart)
- App Store 审核准备 (5 项隐私描述 + entitlements + background modes)

---

## ✅ Phase 6: Web CV 管线 (MediaPipe + Web Worker) — 已完成

**目标**: Web 作为门槛最低的流量漏斗端，必须在全终端具备独立跑通网球动作判定分析的能力，但不能被复杂算法卡死渲染引擎。

### 1. 独立计算线程拓荒
- `mediapipe.worker.ts` 的建立。核心理念是不让主线程在做 WebGL 和复杂矩阵张量运算时阻断用户的操作滚动。

### 2. 视觉流管线
- 通过 WebRTC 读取摄像头，以固定帧率向 Worker 发送离屏 Canvas 获取到的 `ImageData` 或 `ImageBitmap`。
- MediaPipe Pose 引擎分析后返回身体各路节点的三维/二维空间坐标。前端进行跟手实时的红绿节点描边及网球挥拍预判。

---

## 📱 Phase 7: iOS 端高性能 CV 管线 (MediaPipe + CoreML)

**目标**: 在 iOS 端复用 MediaPipe 姿态检测引擎，保持与 Web 端及 MyTennis 完全一致的 33-landmark 拓扑和策略阈值，配合 CoreML 球体追踪实现原生高性能 CV 管线。

> **核心决策**: 选择 MediaPipe-first 而非 Vision Framework，原因：MyTennis 所有 Strategy 的角度阈值基于 MediaPipe 33-landmark 索引（11/12 肩、13/14 肘等），切换 Vision 需重写 PoseContext + 全部阈值重新调参。MediaPipe iOS SDK 通过 GPU delegate 同样可利用 Apple GPU 加速。

### 7.1 姿态检测层（MediaPipe iOS 移植）

- **SPM 依赖**: 添加 `MediaPipeTasksVision` package + 模型文件（.task lite/full/heavy 按性能需求选择）。
- **移植 PoseLandmarkerService**: 从 MyTennis 移植 `PoseLandmarkerService` → ACE `CVService`，保留 GPU/CPU delegate 配置。
- **移植 PoseContext**: 保留 33 landmarks + lazy 角度/距离计算，新增 EMA 帧间平滑（α=0.3）。
- **CameraManager 扩展**: 当前仅支持 `AVCapturePhotoOutput`（拍照），需添加 `AVCaptureVideoDataOutput` 输出逐帧 `CMSampleBuffer` 供 CV 管线消费。
- **阈值验证**: 保留 MyTennis 检测参数（detection 0.7, presence 0.6, tracking 0.7），确保策略可直接复用。

### 7.1b (P2) Vision Framework 适配器（可选优化）

- 定义 `PoseBackendProtocol` 抽象层，使 MediaPipe 和 Vision 可互换。
- Vision `VNDetectHumanBodyPoseRequest` 的关节拓扑与 MediaPipe 33-landmark 完全不同（数量、ID、坐标系），需构建映射适配器。
- 适用场景：A/B 对比 NPU (Vision) vs GPU (MediaPipe) 的性能差异，在确认精度无损后可渐进切换。

### 7.2 动作检测引擎（Swift 版，移植 MyTennis + ACE 增强）

- 直接复用 MyTennis 的 `ActionRecognizer.swift` + 各 Strategy 文件作为起点。**注意**: 所有 Strategy 紧耦合 MediaPipe 33-landmark 拓扑（landmark 索引如 11/12=肩, 13/14=肘, 15/16=腕），这也是 Phase 7.1 选择 MediaPipe-first 的核心原因。若未来引入 Vision (7.1b)，必须通过 `PoseBackendProtocol` 适配器做 landmark 映射。在此基础上增加：
  1. **`StrokeQualityScore`** — 每次击球输出 0-100 评分 + 各阶段角度偏差明细
  2. **帧间 EMA 平滑** — 在 `PoseContext` 初始化时对 landmark 做平滑
  3. **容错窗口 (3帧)** — 替换 MyTennis 的硬重置逻辑
  4. **冷却期 (500ms)** — 替换 MyTennis 的清空 buffer 逻辑
  5. **截击策略 `VolleyDetectionStrategy`** — 新增
- 文件结构保持与 MyTennis 一致：
  ```
  ios/ACE/Services/CV/
  ├── PoseContext.swift                  — 移植+增强
  ├── ActionRecognizer.swift             — 移植+增强
  ├── VideoRingBuffer.swift              — 移植（增加降采样）
  ├── Strategies/
  │   ├── PoseDetectionStrategy.swift    — 协议
  │   ├── ForehandStrategy.swift         — 移植+评分
  │   ├── BackhandStrategy.swift         — 移植+评分
  │   ├── ServeStrategy.swift            — 移植+评分
  │   └── VolleyStrategy.swift           — 新增
  └── BallTracker.swift                  — 新增
  ```

### 7.3 球体追踪（CoreML）

- **模型**: YOLOv8-nano 转 CoreML 格式 (.mlmodel)，专门微调网球检测（单类别，模型体积 < 5MB）。
- **推理管线**: `VNCoreMLRequest` + `VNImageRequestHandler`，与姿态检测共用同一帧 `CMSampleBuffer`，顺序执行两个 Vision 请求。
- **帧间关联**: 与 Web 端相同的卡尔曼滤波逻辑，Swift 实现。

### 7.4 VideoRingBuffer 增强

- 在 MyTennis `VideoRingBuffer.swift` 基础上增加：
  1. **可配置分辨率降采样** — 录制保持原始分辨率，buffer 存储可选 720p 缩略帧，支持 5 秒窗口而不崩溃（MyTennis 3 秒 = 250MB 已是极限）。
  2. **内存压力监听** — 注册 `UIApplication.didReceiveMemoryWarningNotification`，低内存时自动缩短 buffer 窗口。
  3. **帧数 + 时间 + 字节数三重清理**（MyTennis 只有帧数 + 时间）。

### 7.5 CacheManager 集成 + 离线策略

- Phase 5c 已定义 `CacheManager.swift` 的 4 个 `@Model`（Session/Event/Feed/Chart），但尚未集成到任何 ViewModel。
- **ViewModel 集成**: 各 ViewModel（Feed/Events/Data/Profile）在数据加载时先读 SwiftData 缓存、再异步刷新远端数据。
- **Staleness TTL**: 每种缓存类型设独立 TTL（Feed 5min, Events 10min, Sessions 30min），过期后静默后台刷新。
- **冲突解决**: 离线期间用户操作（如加入活动）暂存本地队列，网络恢复后按 last-write-wins 策略同步。

### 7.6 Metal Overlay 渲染

- 使用 `CAMetalLayer` 或 SwiftUI `Canvas` 在相机预览上方叠加实时骨骼渲染。
- 渲染内容与 Web 端 Canvas overlay 对齐：骨骼、角度标注、动作标签、球体标记。

### 7.7 数据同步

- 训练结束后，通过 `supabase-swift` 将 `StrokeEvent` 和 `BallTrackingEvent` 批量上传到与 Web 端相同的 Supabase 表。
- 两端数据结构完全一致，AI 洞察层（Phase 8）无需区分数据来源。

> **架构指引**: 非 Supabase 的外部 API（如 App Store Server API、第三方体育数据）应通过 protocol 抽象封装（参考 MyTennisApp 的 `APIRequest` + `APIManager` 模式），而非散落的裸 URLSession 调用。Supabase SDK 负责核心数据层，protocol 层负责外围集成。

---

## 🧠 Phase 8: AI 智能层 — 数据洞察 + Chatbot + 语义执行 + 自动匹配

**目标**: 基于 Phase 6/7 产出的 CV 数据 + 用户运动数据，构建完整的 AI 智能交互层，让用户通过自然语言对话即可获得所有个性化服务。

> **核心技术**: LLM (Gemini / Claude API) + Function Calling + RAG + 结构化数据聚合

### 8a: AI 基础设施 + 数据洞察

#### 8a.1 LLM 接入层
- 建立 `app/api/ai/chat/route.ts` — Streaming SSE 端点，对接 `@google/genai`（已有依赖）或 Anthropic Claude API。
- System Prompt 模板管理：`lib/ai/prompts/` — 针对不同场景（洞察、教练、闲聊）的预设 prompt。
- 输出约束：所有结构化建议强制 JSON Schema output，保证前端可解析渲染。

#### 8a.2 用户数据聚合层（RAG 上下文）
- 每次 AI 调用前，从 Supabase 拉取用户上下文构建 prompt：
  - `training_sessions` — 近 30 天训练频度/时长
  - `stroke_events` — 技术指标趋势（正手/反手评分变化曲线）
  - `session_metrics` — 体能数据（心率、卡路里）
  - `users` — 身体特征、NTRP 等级、运动目标
  - HealthKit 同步数据（iOS 端）
- 建立 `user_ai_profile` 表 — 由定时 Supabase Edge Function 从运动数据聚合刷新的用户画像摘要，避免每次对话都全量查询。

#### 8a.3 AI 数据洞察功能
- 基于聚合数据 + LLM 生成个性化建议：
  - **训练建议**: 根据近期数据趋势，识别薄弱环节，推荐针对性训练方案
  - **改进建议**: 基于 CV 产出的动作评分，指出具体的姿势偏差和矫正方法
  - **训练计划**: 结合用户目标和当前水平，生成周/月训练计划
  - **装备建议**: 根据打法特征（底线型/网前型/全场型）推荐球拍线/鞋
- 新增类型：`TrainingInsight`, `TrainingPlan`, `EquipmentRecommendation`

### 8b: AI Companion Chatbot + 语义执行

#### 8b.1 Stateful 对话系统
- 升级现有 `AICompanion.tsx` / `AICompanionView.swift` 从 Mock 到真实 LLM 对话。
- 对话持久化：
  ```sql
  ai_conversations    — 对话 session（user_id, created_at, title, summary）
  ai_messages         — 消息记录（conversation_id, role, content, tool_calls, created_at）
  ```
- 长期记忆策略：最近 20 轮对话完整保留 + 更早对话由 LLM 生成摘要压缩存入 `ai_conversations.summary`。
- Streaming 逐字渲染：Web 端用 `ReadableStream`，iOS 端用 `AsyncStream`。

#### 8b.2 Function Calling / 自然语言语义执行
- 定义 AI 可调用的工具集 `lib/ai/tools.ts`，**直接映射现有 `lib/services/` 业务函数**：
  ```typescript
  const AI_TOOLS = [
    { name: 'create_event',    handler: createEventAction,   description: '创建网球活动/约球' },
    { name: 'search_events',   handler: getEvents,           description: '搜索可加入的活动' },
    { name: 'join_event',      handler: joinEventAction,     description: '加入指定活动' },
    { name: 'get_training_data', handler: getWeeklyOverview,  description: '查询训练数据' },
    { name: 'get_highlights',  handler: generateHighlightReel, description: '生成高光视频' },
    { name: 'find_players',    handler: matchPlayers,        description: '匹配球友' },
    { name: 'schedule_session', handler: createTrainingPlan,  description: '安排训练计划' },
  ];
  ```
- 执行流程：用户自然语言 → LLM 解析意图 → 返回 `tool_call` → 后端执行对应 Server Action → 结果返回 LLM → LLM 生成自然语言确认 → 用户看到结果。
- 示例："帮我发布一场明天下午4点网球中心的邀约" → `create_event({ date: "2026-03-19", time: "16:00", location: "网球中心", type: "SINGLE" })` → "已为你创建明天下午4点在网球中心的约球活动 ✓"

### 8c: 高光剪辑 + 自动匹配

#### 8c.1 高光视频自动剪辑
- 依赖 Phase 6/7 产出的 `stroke_events` 数据。
- **高光评分算法**（Server-side）：按击球评分、球速、得分球、Ace 等维度加权排序，取 Top N。
- **视频剪辑**：
  - Web 端：FFmpeg.wasm 浏览器端剪辑（避免上传原始长视频）
  - iOS 端：`AVMutableComposition` + `AVAssetExportSession` 原生剪辑
- **输出**: 高光视频 (MP4) + 关键帧截图 (JPEG)
- **分享**: Web Share API (Web) / `UIActivityViewController` (iOS)
- Service 扩展：`lib/services/highlights.ts` — `generateHighlightReel()`, `getHighlightFrames()`, `shareHighlight()`

#### 8c.2 自动匹配系统
- **匹配算法**（纯加权评分，不需要 ML）：
  - 输入：当前用户 NTRP 等级、偏好（单打/双打）、位置、可用时间段
  - 候选池：符合基本条件的活跃用户 + 开放活动
  - 评分维度：技术水平差距权重（NTRP ±0.5 优先）、地理距离、时间重叠度、历史对战/社交关系
  - 排序 → Top K 推荐
- 新增 Supabase 表：
  ```sql
  user_preferences    — 用户匹配偏好（偏好时间段、场地、对手水平）
  match_history       — 匹配历史（用户反馈用于权重微调）
  ```
- 可通过 Chatbot Function Calling 触发："帮我找个水平差不多的人打球" → `find_players({ ntrp_range: "±0.5", availability: "this_weekend" })`
