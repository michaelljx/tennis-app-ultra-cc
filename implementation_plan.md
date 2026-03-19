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

## 💅 Phase 5e: iOS Typography & Color Contrast Polish (拟议)

**目标**: 解决 Light/Dark 模式硬编码颜色导致的不可见问题，提升全场景字体颜色的 WCAG 横向对比度，并在美学上优化字体组合策略。

### 1. 颜色标量自适应重构 (`Theme.swift`)
- 将静态的 `aceSecondary` 改造为 Adaptive Color（Dark 保持 `#A09488`，Light 加深为 `#7A6F65` 以符合 4.5:1 对比度）。
- 新增 `acePremiumText`（Light `#9E804D`，Dark `#C9A86C`）专用于浅色模式下的黄金文本展示，保证在白色卡片 (`aceSurface`) 上的可读性。
- 新增 `aceAccentText`（Light `#9E5D43`，Dark `#C4785A`）用于对应的橘石色文本加深。

### 2. 界面适配与 Bug 修复
- **LoginView**: 将 Mock 登录按钮文字由 `.aceBlack` 改为自适应的 `.aceBase`。在 Light 模式下，`.acePrimary` 背景变为黑色时，文字会变成浅金色，彻底解决隐形 Bug。
- **全局字体规则清洗**: 将按钮和 Badge 上的短文字（如 "GO FOR SWING", "MY" 等）由 `.aceMono` 替换为 `.aceBody(weight: .bold)`。保留 `.aceMono` **仅用于纯数字和统计数据**（增添 `.monospacedDigit()` 优化），提升现代精致感。
- **Feed 流阅读体验优化**: 在 `HomeFeedView` 和评论区的长文本中加入 `.lineSpacing(4)` 提升阅读呼吸感。
- **静态颜色排查**: 扫除 `AnalysisView` 和 `TrainingReportView` 中遗留的硬编码 `.foregroundColor(.white)`，替换为规范的动态对比色 `.aceContrast`。

### 3. API 变更影响范围
本步骤仅涉及 UI 视图层的 `@ViewBuilder` 调整与 `Theme.swift` 扩展，不破坏任何已有的逻辑、架构或网络/据库请求。属于纯粹的前端美学抛光。

### 4. 验证方法 (Verification Plan)
1. **自动构建测试**:
   - 运行 `xcodebuild -project ios/ACE/ACE.xcodeproj -scheme ACE -sdk iphonesimulator clean build`，确保无编译错误。
2. **人工视觉验收 (Manual Testing)**:
   - 启动 iOS 模拟器后，进入 iOS 设置切换 "外观" (Appearance) 为 Light Mode 和 Dark Mode。
   - 打开 App 进入 LoginView，确认两个模式下的 Sign In 按钮的字体均清晰可见且对比鲜明。
   - 浏览各个 Tab（Home, Activity, DataCenter），检查是否有看不见的或者过于刺眼的浅金色文字，确保 Premium 色调文字在 Light 模式下呈现为优雅深金。

---

## ✅ Phase 6: Web CV 管线 (MediaPipe + Web Worker) — 已完成

**目标**: Web 作为门槛最低的流量漏斗端，必须在全终端具备独立跑通网球动作判定分析的能力，但不能被复杂算法卡死渲染引擎。

### 1. 独立计算线程拓荒
- `mediapipe.worker.ts` 的建立。核心理念是不让主线程在做 WebGL 和复杂矩阵张量运算时阻断用户的操作滚动。

### 2. 视觉流管线
- 通过 WebRTC 读取摄像头，以固定帧率向 Worker 发送离屏 Canvas 获取到的 `ImageData` 或 `ImageBitmap`。
- MediaPipe Pose 引擎分析后返回身体各路节点的三维/二维空间坐标。前端进行跟手实时的红绿节点描边及网球挥拍预判。

---

## 📱 Phase 7: iOS 端高性能计算视觉爆发 (CoreML & Vision)

**目标**: 利用苹果引以为傲的 Neural Engine (NPU)，真机突破 Web 环境性能壁垒，做硬核的零延迟生物力学反馈。

### 1. 原生视觉层
- 彻底弃用 Web 环境的轻量级计算。基于原生 `AVFoundation` 的摄像头捕获，直接将视频帧塞入 iOS 自带的 `Vision Framework` 或我们自定义导出的 `CoreML` 网球动作判断模型中。
- 获取极端的高帧率（60FPS+的检测捕捉率），以此实现毫秒级的姿态矫正，在最终端上达到专业级体能评测反馈级别的应用顺滑度。
