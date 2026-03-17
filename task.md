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

## Phase 4: Web Responsive Architecture
- [ ] 4.1 Remove hard `max-w-md` mobile container constraints in Layout
- [ ] 4.2 Build adaptive desktop Sidebar / Navigation strategy
- [ ] 4.3 Build verification & E2E Responsive UI check

## Phase 5: Native SwiftUI iOS App
- [ ] 5.1 Initialize isolated Xcode workspace & MVVM folders
- [ ] 5.2 Supabase Swift SDK linkage
- [ ] 5.3 iOS Native UI Components development replicating Web layout designs
- [ ] 5.4 Native Integrations: Sign In with Apple, APNs, HealthKit

## Phase 6: Web Computer Vision (MediaPipe)
- [ ] 6.1 Set up Web Workers for computation offloading
- [ ] 6.2 Integrate MediaPipe logic inside Worker boundaries
- [ ] 6.3 Canvas overlay connection from Video/Camera streams

## Phase 7: iOS Native Computer Vision (CoreML)
- [ ] 7.1 Tap into iOS Vision framework / CoreML
- [ ] 7.2 Native AVFoundation video feed interception
- [ ] 7.3 Real-time posture rendering on iOS Canvas/Overlay
