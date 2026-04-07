# ACE — AI-Native Tennis Lifestyle App

## Project Status

- **Current Phase**: Phase 7b (CTR-GCN + 音频哨兵) | Phase 7a ✅ 完成 (2026-04-07)
- **Active Branch**: `feature-CV-model`
- **Phase Tracker**: `task.md` (check before any work — 含 7a 完成审查记录)
- **Full Roadmap**: `implementation_plan.md` (8 phases — 含 7a 教训总结)
- **Architecture Doc**: `architecture.md` (含 7.8 节 Phase 7a 实际管线详情)
- **CV 技术方案**: `tennis_vision_plan.docx.md`（完整的模型训练与 iOS 端架构设计）
- **Python 训练仓库**: 独立 Git 仓库（`tennis-vision/training`），不在本仓库内
- **iOS CV 代码**: Phase 7 期间在本仓库 `ios/ACE/CV/`，接口稳定后提取为独立 Swift Package

## Tech Stack

**Web (Phase 1-6)**:
Next.js 15 (App Router) · TypeScript 5.9 (strict) · React 19 · Tailwind CSS v4 · motion (Framer Motion) · lucide-react · Recharts · next-themes · clsx + tailwind-merge + class-variance-authority

**iOS (Phase 5)**:
SwiftUI · supabase-swift · Swift Charts · HealthKit · APNs · SwiftData

**iOS CV (Phase 7 新增)**:

| 层级 | 技术 | 说明 |
|------|------|------|
| 骨骼提取 | VNDetectHumanBodyPoseRequest | 17 COCO keypoints, ANE 加速 |
| 事件触发 | Audio 1D-CNN + VNDetectTrajectoriesRequest | 音频哨兵 + 轨迹验证，事件驱动 |
| 动作分类 | CTR-GCN (CoreML INT8, ~1.5MB) | 5 类：正手/反手/发球/截击/无效 |
| 个人适配 | MAML delta model (FP16, <500KB) | 40 次击球校准 |
| 自监督预训练 | AimCLR (训练仓库, PyTorch) | 减少 60% 标注量 |

## Architecture Rules

1. **Zustand is UI-only** — sidebar state, modal state, theme preference. Never store business/list data in Zustand.
2. **All data access through `lib/services/`** — Mock Service Layer now, Supabase later. Page components never contain inline mock arrays.
3. **RSC migration path** — Pages start as `'use client'` (Phase 2). Convert to Server Components in Phase 3 when Supabase is integrated.
4. **`types/index.ts` is the single source of truth** — 45+ exported interfaces. All services and components import from here.
5. **CSS-first responsive layout** — All responsive breakpoints via Tailwind `md:` prefix (768px). Zero JS conditional rendering for layout changes. Desktop sidebar (`w-60`) is `hidden md:flex`, BottomNav is `md:hidden`. Main content offsets with `md:ml-60`.
6. **iOS CV 模块边界清晰** — 所有 CV 管线代码在 `ios/ACE/CV/` 目录下，子目录按职责划分（Pipeline/Audio/Vision/Classifier/Models）。不散落到 Services/ 或 ViewModels/ 等其他目录。Phase 7d 可选择将 CV/ 提取为独立 Swift Package（视 API 稳定度决定）。
7. **Python 训练管线在独立仓库** — AimCLR 预训练、CTR-GCN 训练、MAML 元学习、模型转换（PyTorch → ONNX → CoreML）均在 `tennis-vision/training` 独立仓库进行。本仓库只接收导出的 `.mlpackage` 模型文件。

## Coding Conventions

### Styling
- `cn()` from `@/lib/utils` for all className composition
- Tailwind CSS v4 `@theme` tokens — never hardcode hex colors
- Design tokens: `bg-base`, `bg-surface`, `text-primary`, `text-secondary`, `text-accent`, `text-premium`, `bg-primary`, `bg-accent`, `bg-premium`
- Dark mode via `.dark` class (next-themes)

### Typography
- `font-display` (Cormorant) — headings
- `font-sans` (Outfit) — body text
- `font-mono` (IBM Plex Mono) — stats, numbers, data

### Components
- `PageTransition` + `StaggerItem` wrapping for all page content (motion-based)
- Icons: `lucide-react` only
- Animations: `motion` library (not raw CSS transitions)
- Import alias: `@/` for project root

### Language
- Code: English (variables, comments, commit messages)
- Documentation files: Chinese (中文)

## File Organization

```
# Web (Next.js)
app/<route>/page.tsx          # Pages
app/<route>/loading.tsx       # Suspense loading states
app/<route>/error.tsx         # Error boundaries
components/<Name>.tsx         # Shared components
types/index.ts                # All type contracts (single file)
lib/constants/<name>.ts       # Shared constants (nav items, etc.)
lib/services/<domain>.ts      # Data access layer (Phase 2+)
lib/stores/<name>.ts          # Zustand stores — UI only (Phase 2+)
hooks/use-<name>.ts           # Custom hooks
lib/utils.ts                  # Utilities (cn, etc.)

# iOS (SwiftUI)
ios/ACE/Models/Types.swift    # Swift 类型契约（对齐 types/index.ts）
ios/ACE/Services/             # DataService, Supabase, Cache, Camera, HealthKit
ios/ACE/ViewModels/           # MVVM ViewModels
ios/ACE/Views/                # SwiftUI Views (按功能分组)

# iOS CV (Phase 7 — 开发期在本仓库，后续提取 SDK)
ios/ACE/CV/Types/             # CV 类型定义 (CVTypes.swift — StrokeEvent/StrokeType/CVSession 等)
ios/ACE/CV/Pipeline/          # 5 级异步管线调度 (CVPipelineCoordinator, FrameBuffer, CVCaptureSession)
ios/ACE/CV/Audio/             # 音频哨兵 (AVAudioEngine + MFCC + CoreML) — Phase 7b
ios/ACE/CV/Vision/            # VNDetectHumanBodyPoseRequest + 骨骼归一化 + 可视化 overlay
ios/ACE/CV/Classifier/        # CTR-GCN CoreML 推理 + MAML delta 加载 (StrokeClassifier 协议)
ios/ACE/CV/Persistence/       # SwiftData 本地模型 (LocalCVSession, LocalStrokeRecord @Model)
ios/ACE/CV/Models/            # .mlpackage 模型文件 (从训练仓库导入)
ios/ACE/ViewModels/RecordingViewModel.swift   # TennisVisionDelegate 实现
ios/ACE/Views/Analysis/CalibrationView.swift  # MAML 校准引导 UI
```

## Agent Guardrails

- **Never skip phases** — read `task.md` to confirm current phase before making changes
- **Never add `any` types** — use proper typing from `types/index.ts`
- **Never hardcode mock data in page components** — extract to `lib/services/`
- **Never store business data in Zustand** — Zustand is for UI state only
- **Never hardcode colors** — Web: use `@theme` tokens from `globals.css`; iOS SwiftUI: use ACE design system tokens from `Theme.swift` (aceBase, aceSurface, acePrimary, aceContrast, aceAccent, acePremium, aceBlack, aceError, aceSuccess)
- **Always use TypeScript strict mode**
- **Always verify with `npm run build`** before claiming Web task completion
- **Always wrap page content** in `PageTransition` + `StaggerItem`
- **Never write Python training code in this repo** — 训练管线（AimCLR/CTR-GCN/MAML）在独立仓库 `tennis-vision/training`
- **Phase 7 data stays local** — 算法测试阶段用 SwiftData 本地持久化，不写 Supabase。Phase 7d 尾部统一切换
- **Keep CV module boundary clean** — 所有 CV 代码在 `ios/ACE/CV/` 下，不散落到其他目录，方便后续可选提取 SDK
- **CV 坐标变换必须全路径验证** — 替换模型时 (BiLSTM→CTR-GCN)，先用已知视频验证坐标对齐（实时 .right / 离线 .up / 横屏 / 竖屏 四条路径），再接入管线。这是 Phase 7a 最大教训
- **模型前处理必须与训练一致** — KeypointNormalizer 仅用于显示 overlay，模型输入使用 raw coords + x↔y swap。确保 iOS 推理前处理与 Python 训练前处理完全一致
- **frameStride 与模型窗口紧耦合** — BiLSTM: 20 帧窗口, stride=5 (30fps→6fps→3.3s 窗口)。CTR-GCN 改 45 帧时必须同步调整
