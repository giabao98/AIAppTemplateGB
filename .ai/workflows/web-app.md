# Workflow Playbook: Web App (SSR / SPA / Full-Stack)

> **Phạm vi (Scope):** Áp dụng cho web app và full-stack web dùng **Next.js, React/Vite, Vue/Nuxt, SvelteKit, Astro**.
> **Precedence & Conditional Loading:** `AGENTS.md` và `.ai/AI_WORKFLOW.md` là luật gốc; playbook này bổ sung quy trình và checklist chuyên biệt cho nền tảng Web. Chỉ đọc file này khi `.ai/PROJECT_CONTEXT.md` khai báo `Workflow Playbook: .ai/workflows/web-app.md`. Với `.ai/TASTESKILL.md`: đọc **Sections 0–3** cho kiến trúc/data flow, và load **Sections 4–14 + Appendices** khi làm Frontend UI/UX, landing page, visual components hoặc redesign.

---

## Giai đoạn 1: Ý tưởng & Phân tích Nghiệp vụ (Ideation & Discovery)

- **Skills kích hoạt:** `brainstorming`, `business-requirements-analyst`.
- **Phỏng vấn Kickoff (3–5 câu theo `AGENTS.md` Section 0):**
  1. **Rendering & Stack:** Cần SSR/SSG chuẩn SEO (Next.js, Nuxt, SvelteKit, Astro) hay SPA nội bộ (React/Vite)? Dùng UI system nào (Tailwind, shadcn/ui, Radix, MUI)?
  2. **Đối tượng & Phân quyền:** B2B SaaS, Consumer hay Internal tool? Có roles (Admin/Member/Guest), OAuth/SSO, hay multi-tenant không?
  3. **Dữ liệu & Realtime:** Dùng API backend tách riêng hay full-stack (Server Actions / API Routes)? Có cần WebSocket/SSE hay offline cache không?
  4. **Trình duyệt & Hạ tầng:** Yêu cầu responsive (Mobile/Desktop), đa ngôn ngữ (i18n)? Deploy trên Vercel, Cloudflare Pages/Workers, Netlify hay Docker?
- **Chốt MVP & Khởi tạo State:**
  - Xác định core user journeys, non-goals của MVP và acceptance criteria theo `.ai/TEMPLATE_SPEC.md`.
  - Điền Section 1 & 2 của `.ai/PROJECT_CONTEXT.md`, bắt buộc đặt **`Version: 0.0.1`**.

---

## Giai đoạn 2: Thiết kế Kiến trúc & Contract (Architecture & Design)

- **Skills kích hoạt:** `system-design-architect`, `writing-plans`, `.ai/TASTESKILL.md` (**Sections 0–3** cho kiến trúc; **Sections 4–14 + Appendices** cho UI/UX).
- **Design Read & Three Dials:** Xuất 1 dòng *Design Read* và chốt `DESIGN_VARIANCE / MOTION_INTENSITY / VISUAL_DENSITY` trước khi thiết kế giao diện; khóa 1 hệ palette và typography nhất quán.
- **Kiến trúc Routing, RSC & State Separation:**
  - **Server vs Client Boundary:** Mặc định dùng Server Components (RSC) / Server Loaders để fetch dữ liệu, giữ secret trên server và tối ưu SEO; chỉ gắn `'use client'` ở leaf components có state/event.
  - **Service Layer Separation:** Tuyệt đối không gọi `fetch`/DB trực tiếp trong UI component; tách toàn bộ API calls vào `src/services/` hoặc `src/lib/api/` kèm typed DTO và error mapper.
  - **State Management:** Dùng URL search params cho filter/sort/pagination; React Query/SWR cho server cache; Zustand/Pinia/Redux chỉ cho global UI/session state.
- **UX, SEO, Security & Blueprint thư mục:**
  - Thiết kế đủ 4 UI states (`loading skeleton / empty / error / optimistic rollback`) và responsive breakpoints (375px, 768px, 1440px).
  - Thiết kế auth session (`HttpOnly`, `Secure`, `SameSite=Lax/Strict` cookie), CSRF token/origin check, CORS whitelist và Content-Security-Policy (CSP) chống XSS.
  - Chốt chiến lược SEO: metadata động, OpenGraph, canonical URL, `robots.txt` và `sitemap.xml`.
  - **Blueprint chuẩn:**
    - `src/app/` hoặc `src/routes/` (routing, layouts, error/loading boundaries)
    - `src/components/ui/` (primitives) & `src/components/features/` (feature UI)
    - `src/services/` (API/service layer) & `src/stores/` (global state)
    - `src/types/`, `src/lib/` (validators, formatters, constants) & `tests/` (`unit/`, `e2e/`)

---

## Giai đoạn 3: Khởi tạo & Môi trường Phát triển (Setup & Scaffolding)

- **Toolchain & Strict Mode:**
  - Bật TypeScript `strict: true` (`noImplicitAny`, `noUncheckedIndexedAccess`), ESLint (plugin framework + `eslint-plugin-jsx-a11y`), Prettier/Biome.
  - Kiểm tra `package.json` trước khi import bất kỳ thư viện nào; cài đặt Playwright (`npx playwright install`) nếu dự án dùng E2E.
- **`.gitignore` bổ sung cho Web:** `.next/`, `.nuxt/`, `.svelte-kit/`, `.astro/`, `dist/`, `build/`, `.vercel/`, `.netlify/`, `.env*.local`, `playwright-report/`, `test-results/`, `coverage/`.
- **Biến môi trường & Secrets:**
  - Tạo `.env.example` liệt kê đầy đủ biến nhưng để trống secret.
  - Tách biệt nghiêm ngặt public env (`NEXT_PUBLIC_*`, `VITE_*`, `PUBLIC_*`) với server-only env (`DATABASE_URL`, `AUTH_SECRET`, OAuth/API secrets).
- **Đồng bộ Manifest & Commands:**
  - Đặt `"version": "0.0.1"` trong `package.json` khớp `.ai/PROJECT_CONTEXT.md`.
  - Điền đủ Section 3 (`Install`, `Dev`, `Test`, `Lint`, `Typecheck`, `Build`) trong `.ai/PROJECT_CONTEXT.md`.

---

## Giai đoạn 4: Phát triển Tính năng (Iterative Development)

- **Skills kích hoạt:** `test-driven-development` (bắt buộc cho business logic, validators, stores, hooks), `ponytail` (giữ code tối giản, YAGNI, tránh abstraction thừa).
- **Engineering Guardrails (Web):**
  - **Form & Mutation:** Dùng schema validation dùng chung client/server (Zod/Valibot); luôn có double-submit guard (disable + spinner) và optimistic update có rollback khi API fail.
  - **Hydration & Rendering:** Không đọc `window`, `localStorage`, `Math.random()` hay format date theo timezone local trực tiếp lúc SSR render gây hydration mismatch.
  - **Media, Fonts & Layout Stability:** Dùng `<Image>`/responsive `srcset` kèm `width`/`height` hoặc `aspect-ratio` để chống CLS; preload font với `display: swap`; dùng icon library chuẩn (`lucide-react`, `phosphor`), không hand-roll SVG.
  - **Security Hygiene:** Tránh `dangerouslySetInnerHTML` (nếu bắt buộc phải sanitize bằng DOMPurify); kiểm tra không bundle nhầm server secrets vào client chunk.
- **Pitfalls hay gặp:** Fetch tuần tự gây waterfall trong nested components (đổi sang `Promise.all`/parallel server loaders); quên cleanup `useEffect`/subscriptions; lạm dụng `useEffect` cho derived state; dùng `any` để né type error.

---

## Giai đoạn 5: Kiểm thử & Verification Evidence Gate (QA & Pre-Release Verification)

- **Skills kích hoạt:** `verification-before-completion`, `systematic-debugging` (khi gặp lỗi render, flake hoặc hydration), `playwright-cli` (kiểm thử trình duyệt thật).
- **Ma trận kiểm thử:**
  - **Unit Tests:** Vitest/Jest cho business logic, state stores, custom hooks, validators và data mappers.
  - **Component Tests:** Testing Library kiểm tra user interactions, keyboard accessibility và đủ edge cases (network timeout, double-submit, empty/error states).
  - **E2E Tests (Playwright):** Chạy critical journeys (Auth, CRUD, navigation, checkout/form) trên Desktop (1440px) & Mobile (375px); assert console/network không có uncaught error hoặc 5xx; luôn đóng session (`playwright-cli close-all`).
- **Checklist Performance, Security & Accessibility (a11y):**
  - **Core Web Vitals:** LCP < 2.5s, INP < 200ms, CLS < 0.1; kiểm tra bundle analyzer không kéo thư viện server/nặng vào client bundle.
  - **Accessibility & SEO:** Semantic HTML (`header/main/nav`), 1 thẻ `h1`/trang, điều hướng đầy đủ bằng bàn phím (`Tab`/`Enter`/`Esc`), focus ring rõ, contrast WCAG AA, `alt` cho ảnh và OG/meta tags hợp lệ.
  - **Security Check:** Verify CSP headers, `HttpOnly`/`Secure` cookies, CORS origin, chạy `npm audit` và kiểm tra build output (`.next/static/` hoặc `dist/`) không lộ server secret.
- **Evidence Gate:** Chạy toàn bộ `Lint`, `Typecheck`, `Test`, `Build` **sau lần sửa cuối** và chỉ báo hoàn thành kèm exit code + output thực tế.

---

## Giai đoạn 6: Đóng gói, Release & Triển khai (Packaging, SemVer & Deployment)

- **Quản lý SemVer:**
  - Nâng version theo SemVer (`0.0.1` → `0.x.0` cho tính năng mới, `1.0.0` khi production-ready; dùng `-alpha`, `-beta`, `-rc`, `SNAPSHOT` cho staging/pre-release).
  - Đồng bộ `"version"` giữa `package.json` và `.ai/PROJECT_CONTEXT.md` (Section 1).
- **Cập nhật tài liệu (Bắt buộc):**
  - Khi nâng **MAJOR** hoặc **MINOR**: **viết lại toàn bộ `README.md`** đúng thực trạng (tổng quan, version, tính năng, cấu trúc thư mục, tech stack, hướng dẫn setup/env/test/run).
  - Cập nhật `CHANGELOG.md` (Keep a Changelog: `Added / Changed / Fixed / Security`) và commit theo **Conventional Commits** (`feat:`, `fix:`, `docs:`, `refactor:`, `test:`, `chore:`).
- **CI/CD, Preview Deploy & Rollback:**
  - **PR Pipeline:** `Install → Lint → Typecheck → Unit/Component Tests → Build → Playwright E2E → Preview Deploy` (Vercel / Cloudflare Pages / Netlify).
  - **Production Deploy:** Chạy trên `main` hoặc release tag; nếu self-host bằng Docker thì dùng multi-stage build (`node:alpine`, non-root user, `HEALTHCHECK`).
  - **Rollback:** Giữ immutable deployments; trên Vercel/Cloudflare/Netlify dùng *Instant Rollback* về deployment trước đó, trên Docker revert về tag SemVer ổn định gần nhất.

---

## Giai đoạn 7: Vận hành, Giám sát & Bảo trì (Post-Deploy & Operations)

- **Error Tracking & Web Vitals:**
  - Tích hợp Sentry (upload source maps trong CI, che PII/token) để bắt lỗi JS runtime, hydration mismatch và SSR crashes.
  - Theo dõi Real User Monitoring (LCP, INP, CLS, TTFB) phân tách theo từng route và nhóm thiết bị (mobile vs desktop).
- **Alerting & Rollback Triggers:**
  - Thiết lập cảnh báo Slack/Telegram/Email khi JS error rate > 1%, 5xx SSR tăng đột biến, hoặc Core Web Vitals tụt ngưỡng SLA sau release.
  - Kích hoạt *Instant Rollback* ngay nếu lỗi chặn user flow chính hoặc memory/SSR latency tăng bất thường sau khi deploy.
- **Bảo trì & Self-Learning:**
  - Cập nhật pages/routes, components/services mới vào `.ai/PROJECT_CONTEXT.md` (Sections 5 & 6).
  - Rà soát định kỳ dependency updates (Dependabot/Renovate) và security advisories.
  - Ghi nhận bẫy hydration, browser quirk, CORS/CSP edge case hoặc rule user chốt vào `.ai/LESSONS_LEARNED.md` (tổng file < 100 dòng).

---

## Quick Gate Matrix (Tóm Tắt Nhanh)

| Giai đoạn | Skills & Tài liệu chính | Exit Gate (Điều kiện qua cổng) |
|---|---|---|
| **1. Ideation & Discovery** | `brainstorming`, `business-requirements-analyst` | Đã hỏi 3–5 câu kickoff; chốt MVP; `PROJECT_CONTEXT.md` có `Version: 0.0.1` |
| **2. Architecture & Design** | `system-design-architect`, `writing-plans`, `TASTESKILL.md` (0–14 + App) | Có Design Read + Dials; chốt RSC/Client boundary, Service layer, auth/CSP & folder layout |
| **3. Setup & Scaffolding** | `AGENTS.md` (Section 1, 5) | Strict mode/lint pass; `.env.example` & `.gitignore` đủ; sync `0.0.1` + Section 3 Commands |
| **4. Development** | `test-driven-development`, `ponytail` | TDD pass cho logic; không gọi DB/fetch trần trong UI; không có `any`/hydration bug |
| **5. QA & Evidence Gate** | `verification-before-completion`, `systematic-debugging`, `playwright-cli` | `Lint`, `Typecheck`, `Test` (Unit+Playwright E2E), `Build` pass sạch; đạt CWV/a11y/CSP |
| **6. Packaging & Release** | `finishing-a-development-branch`, `requesting-code-review` | SemVer sync; viết lại `README.md` (nếu MAJOR/MINOR); `CHANGELOG.md`; CI preview/prod + rollback |
| **7. Post-Deploy & Ops** | `.ai/PROJECT_CONTEXT.md`, `.ai/LESSONS_LEARNED.md` | Sentry + Web Vitals hoạt động; có ngưỡng alert/rollback; đã ghi bài học production |
