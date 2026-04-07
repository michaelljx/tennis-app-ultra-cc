# Tennis App 全栈化完整实施计划 (v5 CV 架构版)

> **核心架构原则**:
> 1. **前后端并行开发**: 通过抽象 Service Layer 和 TypeScript 接口建立「Mock 契约」，前端无需等待真实后端接口即可跑通全链路 UI 与 Server Actions。
> 2. **数据流降级**: Zustand 仅管理纯前端 UI 交互状态，所有业务数据流由 Supabase + Next.js Server Components (RSC) 接管。
> 3. **端侧分离能力**: Web 端与 iOS 端共享同源的 Supabase 数据库与 API 契约，但在 UI 层和 CV 算法层（Web: MediaPipe Web Worker / iOS: Apple Vision + CoreML + 音频哨兵）进行彻底的平台定制优化。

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

## ✅ Phase 2: Mock 契约层与 UI 状态基建 (API Contracts & UI State)

**目标**: 这是实现前后端分离与并行的**最关键节点**。前端将构建一个"以假乱真"的 API 层，完成所有交互串联，而后端只需按契约实现同样的接口即可，后续一键切换。

### 1. 纯 UI 状态池 (Zustand 降级应用)
由于真实业务数据将交由 Server Components 处理，Zustand 在此项目中只负责全局的纯 UI 交互共享。
- 构建 `lib/stores/app-store.ts` 管理客户端层面的高频 UI 标量（如当前激活的全局弹窗状态、侧边栏开合状态、主题倾向）。
- 绝不使用 Zustand 存储从数据库查出来的列表态数据。

### 2. Mock Service 层 (API Contract)
将散落在各个 UI 组件内部的硬编码 mock 数据完全抽离，建立严格的 Service 层。
创建 `lib/services/` 目录，封装带有模拟网络延迟的异步函数，强制返回定义在 `types/index.ts` 的准确结构。

### 3. 前端组件接管 (UI Component Binding)
- 将所有客户端的数据源切换到异步调用 `lib/services`。
- 处理 Loading Spinner 的转圈状态与 Error 的抛出。
- **验收标准**: 前端在无真实后端的情况下，可以模拟出完整的交互闭环体验。

---

## ✅ Phase 3: 真实服务端接入与 RSC 重构 (Server Actions & Supabase)

**目标**: 按下从 Mock 到 Real DB 的切换开关，并全面发挥 Next.js 15 的服务端优势。

### 1. Supabase 数据库直连
- 后端依据 API Contracts，在 Supabase 配置数据表结构与 RLS 防护。
- Auth 闭环：接通 Google Provider 和 Apple Sign-In。
- SSR Client 封装：创建能穿越 RSC 层级的鉴权客户端实例。

### 2. 拥抱 React Server Components (RSC)
- 移除展示型大数据页面顶部的 `'use client'` 声明，转换为异步服务端组件。
- 直接在组件服务器端 `await supabase.from(...)` 抓取数据。

### 3. Server Actions 获取数据表单闭环
- 创建 `app/actions/`，将数据变更提交变为对 Server Actions 的隐式请求。
- Action 内查权改库后调用 `revalidatePath` 触发服务器 UI 刷新。

### 4. 真实 AI 对话通道
- 在 Server Actions 内连接 `@google/genai` API，对接 Streaming 返回真实的网球指导。

---

## ✅ Phase 4: Web 端宽屏自适应架构 (Responsive Architecture)

**目标**: 解锁 Web 端的桌面级全功能体验。

### 1. 解限容器与侧栏分发
- 在 `app/layout.tsx` 完全重写容器逻辑。在 `md:` 断点将底部 BottomNav 翻转为左侧 Sidebar。
- 右侧主应用区使用响应式流体栅栏。

### 2. Web 端全功能畅通保障
- 桌面端交互容错，拖拽上传适配。

---

## ✅ Phase 5: 原生 iOS 体系搭建 (SwiftUI & Native OS)

**目标**: 以原生苹果应用之势占据移动端最高性能与交互体验点位。

### 5a: 项目初始化与基础设施 ✅
- XcodeGen + SPM 管理的独立 SwiftUI 项目
- MVVM 架构：`Models/Views/ViewModels/Services/Utils/`
- `supabase-swift` SDK 集成，Mock/Real 双模 DataService
- Sign In with Apple + Supabase Auth 登录流
- 40+ Codable struct 对齐 `types/index.ts` 类型契约

### 5b: 核心页面 UI 开发 ✅
- 暗色金棕设计系统（Color/Font extensions 对齐 CSS @theme tokens）
- 5-Tab 导航架构（Home/Events/Analyze/Data/My）
- 首页 Social Feed、活动列表、数据中心、个人中心、AI Companion

### 5c: 原生能力集成 ✅
- APNs 推送、HealthKit 数据同步、相机权限 + 原生拍摄
- 离线缓存策略 SwiftData (4 个 @Model)
- App Store 审核准备

### 5d: Dead Button Audit & Fix ✅
- 所有 UI 按钮功能化（导航、状态切换、弹窗、分享）

### Phase 5 延后项 (归入 Phase 7/8)
- **视频播放器**: VideoGallery/PhotoGallery 需 AVPlayer → Phase 7b
- **海报分享编辑器**: 复杂功能 → Phase 8
- **通知导航 deep link**: VIEW_EVENT/VIEW_REPORT → Phase 8
- **APNs token 存储**: registerTokenWithServer() → Phase 8
- **AI 动态回复**: 固定 mock 回复 → Phase 8

---

## ✅ Phase 6: Web CV 管线 (MediaPipe + Web Worker) — 已完成并冻结

> **状态: 已完成并冻结** — Web 端 CV 管线不再变更，独立于 iOS CV 架构运行。Web 使用 MediaPipe 33-landmark + 规则引擎，iOS 使用 Apple Vision 17-COCO + CTR-GCN 深度学习，两条完全独立的技术路线。

**目标**: Web 作为门槛最低的流量漏斗端，具备独立跑通网球动作判定分析的能力。

### 1. 独立计算线程
- `mediapipe.worker.ts`，核心理念是不让主线程在做复杂运算时阻断用户操作。

### 2. 视觉流管线
- WebRTC 读取摄像头，向 Worker 发送 `ImageBitmap`。
- MediaPipe Pose 引擎分析后返回骨骼坐标，实时描边及挥拍预判。

---

## 📱 Phase 7: iOS CV 管线 — Apple Vision + CTR-GCN + 音频哨兵

**目标**: 在 iOS 端构建完整的网球击球动作识别系统，采用事件驱动低功耗架构，精度目标 ≥ 90%，2 小时续航电量消耗 ≤ 30%。

> **核心技术决策**:
> - **骨骼提取**: Apple Vision `VNDetectHumanBodyPoseRequest`（17 COCO keypoints, ANE 加速），替代 MediaPipe — 省电 40%+，无 C++ 桥接
> - **分类模型**: CTR-GCN (CoreML INT8, ~1.5MB)，替代规则阈值引擎 — 精度 ≥ 90%，可泛化个体差异
> - **触发机制**: 音频 1D-CNN 哨兵 + VNDetectTrajectoriesRequest 轨迹验证，替代逐帧推理 — 视觉管线平时休眠，仅击球时唤醒
> - **训练管线**: 独立 Python 仓库（`tennis-vision/training`），AimCLR 自监督预训练 + CTR-GCN + MAML
> - **数据策略**: 开发期 SwiftData 本地 → Phase 7d 切换 Supabase
> - **代码位置**: CV 模块在本仓库 `ios/ACE/CV/`，接口稳定后 Phase 7d 提取为独立 Swift Package

### 7a: 基础管线 + 基线验证 ✅ 完成 (2026-04-07)

**目标**: 跑通数据管线，建立 BiLSTM 基线分类，精度 ≥ 80%，iOS 推理延迟 ≤ 200ms。

#### 7a.1 CV 模块目录结构搭建 ✅
- `ios/ACE/CV/` 下 6 个子目录：`Pipeline/`, `Audio/`, `Vision/`, `Classifier/`, `Persistence/`, `Models/`, `Types/`
- 注: 实际增加了 `Types/` 和 `Persistence/` 独立目录（优于原计划的混合布局）

#### 7a.2 新增 CV 相关 Swift 类型 ✅
- `CV/Types/CVTypes.swift` (150 行) 定义全部 CV 类型（模块自包含）
- SwiftData: `LocalCVSession.swift` + `LocalStrokeRecord.swift`

#### 7a.3 VNDetectHumanBodyPoseRequest 骨骼提取 ✅
- `SkeletonExtractor`: 17 COCO keypoints, 支持 orientation 参数切换 (.right 实时 / .up 离线)
- `KeypointNormalizer`: 髋关节中心化 + 骨骼长度归一化 (仅用于显示 overlay)
- `SkeletonOverlayView`: SwiftUI Canvas 实时渲染骨骼连线 + 关节点

#### 7a.4 BiLSTM 基线模型 CoreML 集成 ✅
- `bilstm_stroke_int8.mlpackage` (~169KB) 导入，INT8 量化
- `StrokeClassifier` 协议 + `CoreMLStrokeClassifier` + `MockStrokeClassifier` (降级方案)
- 自动降级: CoreML warmup 失败 → Mock + UI "DEMO MODE" 提示

#### 7a.5 RecordingViewModel + UI 集成 ✅
- `RecordingViewModel` (TennisVisionDelegate): MVVM 桥接层
- `CVRecordingView`: 全屏录制 + 骨骼 overlay + 击球 badge + 摘要页
- `UploadVideoView`: 视频上传 → `OfflineVideoProcessor` 离线分析 (额外交付)
- `AnalysisView` 导航入口: Record + Upload 双入口

#### 7a.6 SwiftData 本地持久化 ✅
- `CVPersistenceManager` 独立 ModelContainer (与 CacheManager 隔离)
- AVAssetWriter 视频录制 + 方向适配 + 视频文件持久化

#### 7a.7 构建验证 ✅
- Xcode Simulator build: **BUILD SUCCEEDED** (iPhone 17 Pro, iOS 26.4)
- 真机延迟/精度待持续验证 (需实际设备 + 网球场景)

**7a 实际成果 vs 计划**:
- ✅ 超出计划: 额外交付了 OfflineVideoProcessor + UploadVideoView (离线视频分析)
- ✅ 超出计划: AVAssetWriter 视频录制 + 方向自适应
- ✅ 超出计划: CoreML 自动降级到 Mock (DEMO MODE)
- ⏳ 推迟: 真机精度/延迟验证 → 7b 阶段持续进行

**7a 关键教训 (防止 7b 重蹈覆辙)**:

1. **坐标变换是最大痛点**: 训练数据 (Python, portrait video, orientation:.up) 与 iOS 实时推理 (camera, orientation:.right) 的坐标系差异消耗了大量调试时间。**教训**: 替换 CTR-GCN 时，必须先用已知视频验证坐标对齐，再接入管线。
2. **AVAssetWriter 对 PTS 间隙零容忍**: 暂停录制时不能简单停帧，必须 finalize 当前 writer 并在恢复时新开文件，否则 writer 状态损坏。
3. **KeypointNormalizer 仅用于显示**: 模型输入使用 raw 坐标 (仅 x↔y swap + Y flip)，不使用 hip-center 归一化。这是因为训练管线未做 hip-center 归一化。**教训**: 确保 iOS 推理前处理与训练前处理完全一致。
4. **frameStride 与模型设计紧耦合**: BiLSTM 窗口 20 帧, 30fps/5=6fps 采样，刚好 ~3.3 秒窗口。CTR-GCN 改为 45 帧时需同步调整 stride 或 FPS。

---

### 7b: CTR-GCN + 音频哨兵 + 事件驱动管线 (~4 周，对应 Vision Plan P2)

**目标**: CTR-GCN 替换 BiLSTM，集成音频哨兵，构建完整 5 级异步管线，精度 ≥ 90%。

#### 7b.1 CTR-GCN CoreML 模型替换
- 从训练仓库导入 CTR-GCN CoreML INT8 量化模型（~1.5MB）
- 替换 BiLSTM，验证精度提升
- 输入形状：(1, 3, 45, 17) — 45 帧窗口 × 17 关节 × (x, y, confidence)

#### 7b.2 音频哨兵集成
- `AudioSentinel`: AVAudioEngine 16kHz 采样 → 20ms MFCC 特征提取 → 1D-CNN CoreML 推理
- 从训练仓库导入 `audio_sentinel.mlpackage` (<1MB)
- 击球声检测阈值 0.85，误触发率 ≤ 5 次/分钟

#### 7b.3 5 级异步管线完整实现
- Level 1: 音频哨兵常驻低优先级后台队列
- Level 2: 视频缓冲环（2s 滑动缓存，15fps 低功耗采集）
- Level 3: VNDetectTrajectoriesRequest 轨迹验证（球速向量方向突变 > 45°）
- Level 4: 骨骼提取 + CTR-GCN 分类（ANE 加速）
- Level 5: 结果写入 SwiftData + UI 更新（@Published → SwiftUI 刷新）

#### 7b.4 假阳性三级防线
- 第一级：5 类显式建模（无效动作作为独立类别）
- 第二级：音频 + 轨迹双信号锁定（两者任一未触发则忽略）
- 第三级：时序 Soft-NMS（时序 IoU 阈值 0.85，防重复计数）

#### 7b.5 DataCenterView CV 数据展示
- Swift Charts 击球统计图表（各类型占比饼图、置信度分布直方图）
- Session 列表 + 详情页（从 SwiftData 本地读取）
- 历史趋势对比

#### 7b.6 性能调优
- 30fps 目标，GPU/ANE delegate 优化
- 2 小时续航测试（电量消耗 ≤ 30%）
- Instruments profiling（Energy Log + GPU Driver + Neural Engine）
- 热节流对策：检测到降频时切换「仅音频触发」超省电模式

#### 7b.7 AVPlayer 视频回放
- Phase 5 延后项：VideoGallery 集成 AVPlayer
- 录制视频回放 + 逐帧骨骼 overlay（调试模式可开启）

**7b Go/No-Go**: CTR-GCN 准确率 ≥ 90% AND 假阳性率 ≤ 10% AND 2h 电耗 ≤ 30% AND 无 Thermal Throttling 崩溃。

---

### 7c: MAML 校准 + 生产就绪 (~4 周，对应 Vision Plan P3)

**目标**: MAML 个人适配，精度 ≥ 93%，完整 App 功能闭环。

#### 7c.1 CalibrationView — 校准引导 UI
- 新建 `Views/Analysis/CalibrationView.swift`
- 引导用户完成 40 次标准击球（正手/反手/发球/截击各 10 次）
- 进度指示器（各类型完成状态）
- 骨骼序列采集 + 本地暂存

#### 7c.2 MAML 个性化模型
- 校准完成后上传骨骼序列到训练服务器（或 Supabase Edge Function 触发）
- 服务端 5 步梯度更新（30-60 秒完成）
- 下发个性化 delta 模型（<500KB）到设备 Documents 目录
- `TennisVisionConfiguration.personalModelURL` 注入

#### 7c.3 PlayerCVProfile 管理
- 本地记录校准状态：`isCalibrated`, `calibrationStrokes`, `mamlModelVersion`
- 校准重置功能
- 模型版本管理

#### 7c.4 击球记录修正功能
- Session 详情页：长按击球记录可修改分类
- 修正数据记录（`AnnotationFeedback` 类型）
- 数据飞轮：修正数据定期上传供 retraining

#### 7c.5 Session 训练报告生成
- 训练报告：各类击球占比、时间分布、连击记录
- 与 TrainingReportView 对齐（复用现有 UI 结构）
- 与 Phase 8 AI 洞察层的对接接口

#### 7c.6 App Store 审核更新
- Info.plist 新增麦克风权限描述（`NSMicrophoneUsageDescription`: 音频哨兵检测击球声）
- 隐私说明：视频帧不上传，仅上传归一化骨骼坐标
- 音频数据：仅处理 MFCC 特征，原始音频不存储不上传

#### 7c.7 TestFlight Build + 真机全流程验证
- 5-10 名真实球员 Beta 测试
- 边缘案例：逆光、夜间、多人同框、球员靠近摄像头
- iPhone 12（A14 最低配置）全功能测试

---

### 7d: 生产化切换 (~1 周，Phase 7 尾部)

**目标**: 数据从本地切换到 Supabase，CV 模块为 SDK 提取做准备。

#### 7d.1 Supabase 建表
- 创建 4 张 CV 表：`cv_sessions`, `stroke_records`, `player_cv_profiles`, `annotation_feedback`
- RLS 策略配置（本人读写）
- 对应 `types/database.ts` 更新（Web 端类型同步）

#### 7d.2 DataService CV 扩展
- `createCVSession()`, `endCVSession()`
- `batchUploadStrokes([StrokeEvent])`
- `getCVSessions()`, `getStrokeRecords(sessionId:)`
- `updatePlayerCVProfile()`, `submitAnnotationFeedback()`

#### 7d.3 SwiftData → Supabase 持久化切换
- SwiftData 降级为离线缓存层
- 离线队列：网络不可用时暂存本地，恢复后批量同步
- 冲突解决：last-write-wins

#### 7d.4 SDK 提取准备（可选）
- 评估 `ios/ACE/CV/` API 是否已稳定
- 如稳定：提取为独立 Swift Package 仓库，ACE App 通过 SPM URL 依赖
- 如未稳定：推迟到 Phase 8，继续内嵌开发

#### 7d.5 模型动态下载（可选）
- 模型文件从 App Bundle 改为 Supabase Storage 动态下载
- 好处：模型迭代无需 App Store 审核
- 实现：启动时检查模型版本 → 差异下载 → 本地缓存

---

## 🧠 Phase 8: AI 智能层 — 数据洞察 + Chatbot + 语义执行

**目标**: 基于 Phase 7 产出的 CV 数据（cv_sessions + stroke_records）+ 用户运动数据，构建完整的 AI 智能交互层。

> **核心技术**: LLM (Gemini / Claude API) + Function Calling + RAG + 结构化数据聚合

### 8a: AI 基础设施 + 数据洞察

#### 8a.1 LLM 接入层
- 建立 Streaming SSE 端点，对接 `@google/genai` 或 Anthropic Claude API。
- System Prompt 模板管理：`lib/ai/prompts/` — 针对不同场景的预设 prompt。
- 输出约束：结构化建议强制 JSON Schema output。

#### 8a.2 用户数据聚合层（RAG 上下文）
- 每次 AI 调用前，从 Supabase 拉取用户上下文：
  - `cv_sessions` + `stroke_records` — CV 击球数据（Phase 7 产出）
  - `training_sessions` — 训练频度/时长
  - `session_metrics` — 体能数据
  - `users` — NTRP 等级、运动目标
  - HealthKit 同步数据（iOS 端）
- 建立 `user_ai_profile` 表 — 由 Supabase Edge Function 定时聚合的用户画像摘要。

#### 8a.3 AI 数据洞察
- 训练建议：识别薄弱环节，推荐针对性训练
- 改进建议：基于 CV stroke_records 的置信度和分类趋势，指出姿势偏差
- 训练计划：结合用户目标生成周/月计划

### 8b: AI Companion Chatbot + 语义执行

#### 8b.1 Stateful 对话系统
- 升级 `AICompanion.tsx` / `AICompanionView.swift` 从 Mock 到真实 LLM 对话
- 对话持久化：`ai_conversations` + `ai_messages` 表
- 长期记忆：最近 20 轮完整保留 + 更早对话摘要压缩
- Streaming：Web 端 `ReadableStream`，iOS 端 `AsyncStream`

#### 8b.2 Function Calling / 语义执行
- AI 工具集映射现有 `lib/services/` 业务函数：
  - `create_event`, `search_events`, `join_event`
  - `get_training_data`, `get_stroke_analysis`（新增，消费 CV 数据）
  - `generate_highlights`, `find_players`, `schedule_session`

### 8c: 高光剪辑 + 自动匹配 + 高级功能

#### 8c.1 高光视频自动剪辑
- 基于 `stroke_records` 评分排序，取 Top N 高光片段
- iOS 端：`AVMutableComposition` + `AVAssetExportSession`
- Web 端：FFmpeg.wasm 浏览器端剪辑

#### 8c.2 自动匹配系统
- 加权评分算法：NTRP 差距 + 地理距离 + 时间重叠 + CV 数据画像
- 新增 Supabase 表：`user_preferences`, `match_history`

#### 8c.3 海报分享编辑器（Phase 5 延后项）
- 训练成绩海报生成 + 社交分享

#### 8c.4 通知导航 Deep Link（Phase 5 延后项）
- MainTabView 状态管理 + URL scheme
- APNs token → Supabase 存储 + 远程推送触发

#### 8c.5 视频回放 AI Insights Overlay
- 基于 CV 检测结果的实时 AI 标注覆盖层
