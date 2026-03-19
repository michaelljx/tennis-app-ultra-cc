# ACE — AI-Native Tennis Lifestyle App

## Project Status

- **Current Phase**: Phase 6 complete, Phase 5d (iOS dead button audit) complete, Phase 7+8 next
- **Active Branch**: `develop`
- **Phase Tracker**: `task.md` (check before any work)
- **Full Roadmap**: `implementation_plan.md` (7 phases)
- **Architecture Doc**: `architecture.md`

## Tech Stack

Next.js 15 (App Router) · TypeScript 5.9 (strict) · React 19 · Tailwind CSS v4 · motion (Framer Motion) · lucide-react · Recharts · next-themes · clsx + tailwind-merge + class-variance-authority

## Architecture Rules

1. **Zustand is UI-only** — sidebar state, modal state, theme preference. Never store business/list data in Zustand.
2. **All data access through `lib/services/`** — Mock Service Layer now, Supabase later. Page components never contain inline mock arrays.
3. **RSC migration path** — Pages start as `'use client'` (Phase 2). Convert to Server Components in Phase 3 when Supabase is integrated.
4. **`types/index.ts` is the single source of truth** — 45+ exported interfaces. All services and components import from here.
5. **CSS-first responsive layout** — All responsive breakpoints via Tailwind `md:` prefix (768px). Zero JS conditional rendering for layout changes. Desktop sidebar (`w-60`) is `hidden md:flex`, BottomNav is `md:hidden`. Main content offsets with `md:ml-60`.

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
```

## Agent Guardrails

- **Never skip phases** — read `task.md` to confirm current phase before making changes
- **Never add `any` types** — use proper typing from `types/index.ts`
- **Never hardcode mock data in page components** — extract to `lib/services/`
- **Never store business data in Zustand** — Zustand is for UI state only
- **Never hardcode colors** — use `@theme` tokens from `globals.css`
- **Always use TypeScript strict mode**
- **Always verify with `npm run build`** before claiming task completion
- **Always wrap page content** in `PageTransition` + `StaggerItem`
