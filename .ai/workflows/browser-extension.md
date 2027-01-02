# Playbook: Browser Extension MV3 (`browser-extension.md`)

> 🎯 **Phạm vi:** Tiện ích mở rộng trình duyệt chuẩn **Manifest V3** cho **Chrome, Edge, Firefox, Safari** — dùng **WXT, Plasmo, Vite + CRXJS, hoặc Vanilla TypeScript/JS**.
> ⚖️ **Thứ tự ưu tiên:** `AGENTS.md` và `.ai/AI_WORKFLOW.md` là luật gốc bắt buộc; playbook này bổ sung quy trình, kiến trúc MV3 và checklist store review chuyên biệt cho Browser Extension.
> ⚡ **Conditional Loading (`.ai/TASTESKILL.md`):** Đọc **Sections 0–3** khi làm Background Service Worker, Content Scripts hoặc Message Passing. Chỉ nạp thêm **Sections 4–14 + Appendices** khi thiết kế/sửa UI của **Popup, SidePanel hoặc Options page**.

---

## Giai đoạn 1: Ý tưởng & Phân tích Nghiệp vụ (Ideation & Discovery)

- **Skills kích hoạt:** `brainstorming`, `business-requirements-analyst`.
- **Phỏng vấn Kickoff (3–5 câu theo `AGENTS.md` Section 0):**
  1. **Trình duyệt & Framework:** Target Chrome/Edge (Chromium), Firefox, hay cả Safari? Dùng WXT, Plasmo, Vite + CRXJS hay Vanilla TS/JS?
  2. **Bề mặt tương tác (Surfaces):** Extension chạy qua Popup, Side Panel, Options page, DevTools panel, hay tiêm UI trực tiếp vào trang web (Content Script)?
  3. **Quyền hạn & Dữ liệu:** Cần đọc/sửa DOM trang nào (`activeTab` vs domain cụ thể)? Dữ liệu lưu cục bộ (`chrome.storage`) hay đồng bộ Backend API / OAuth?
  4. **Phân phối & Tuân thủ:** Publish công khai lên Chrome Web Store / Firefox AMO / Edge Add-ons hay phân phối nội bộ (Enterprise/Unpacked)? Có cần Privacy Policy không?
- **Chốt MVP & Khởi tạo State:**
  - Chốt 1 luồng giá trị cốt lõi (VD: `Content Script đọc ngữ cảnh → Service Worker xử lý → Popup/SidePanel hiển thị`), ghi rõ non-goals của MVP.
  - Điền Section 1 & 2 của `.ai/PROJECT_CONTEXT.md`, bắt buộc đặt **`Version: 0.0.1`** và `Workflow Playbook: .ai/workflows/browser-extension.md`.

---

## Giai đoạn 2: Thiết kế Kiến trúc & Contract (Architecture & Design)

- **Skills kích hoạt:** `system-design-architect`, `writing-plans`, `.ai/TASTESKILL.md` (**Sections 0–3** cho background/content; **0–14 + Appendices** nếu có Popup/SidePanel/Options UI).
- **Kiến trúc Manifest V3 (MV3) bắt buộc:**
  - **Ephemeral Service Worker:** Background chạy phi trạng thái (bị browser ngủ đông sau ~30s idle). **Tuyệt đối không** lưu state vào biến global trong RAM; dùng `chrome.storage.session`/`local` và `chrome.alarms` thay `setInterval`.
  - **Content Scripts (Isolated World):** Chạy tách biệt JS scope với trang host; khi tiêm UI vào trang phải bọc **Shadow DOM** (hoặc CSS modules/prefix) để tránh vỡ style hai chiều.
  - **Popup / SidePanel / Options UI:** Chỉ chịu trách nhiệm hiển thị & user interaction; mọi API call/business logic nặng đẩy qua Service Layer hoặc Background Worker.
  - **Message Passing Contract:** Định nghĩa discriminated union types chung cho toàn bộ `chrome.runtime.sendMessage` / `chrome.tabs.sendMessage` / `Port` streaming kèm schema validation (Zod/Valibot) ở biên nhận.
  - **Cross-Browser & Storage Abstraction:** Dùng `webextension-polyfill` (`browser.*` Promise API) hoặc lớp chuẩn hóa của WXT để chạy đồng nhất trên Chromium, Firefox và Safari; tách wrapper cho `chrome.storage` (`local`, `sync`, `session`).
- **Bảo mật & Quyền tối thiểu (Least Privilege):**
  - Chỉ xin `permissions` và `host_permissions` tối thiểu (ưu tiên `activeTab`, `scripting`, `optional_permissions` thay `<all_urls>` để tránh bị Store từ chối hoặc gắn cờ review chậm).
  - Tuân thủ nghiêm **MV3 CSP**: cấm `eval()`, `new Function()`, inline `<script>`, và tải remote code từ CDN ngoài.
  - Sanitize mọi dữ liệu lấy từ host DOM hoặc API trước khi render UI (`textContent` hoặc `DOMPurify`, chống XSS).
- **Blueprint thư mục chuẩn:**
  ```text
  src/
    entrypoints/            # Hoặc background/, content/, popup/, sidepanel/, options/
    messaging/              # Typed message contracts (discriminated union) & router
    storage/                # Typed wrapper cho chrome.storage (local, sync, session) + migration
    services/               # API clients, auth PKCE, domain logic tách khỏi UI/Chrome globals
    components/             # UI primitives & Shadow DOM mount helpers (nếu có UI)
  tests/
    unit/                   # Vitest/Jest với mock chrome.*/browser.*
    e2e/                    # Playwright persistent context (--load-extension) + fixture HTML
  ```

---

## Giai đoạn 3: Khởi tạo & Môi trường Phát triển (Setup & Scaffolding)

- **Toolchain & Strict Mode:** Bật TypeScript `strict: true`, cài `@types/chrome` hoặc `webextension-polyfill` types, ESLint, Prettier/Biome; cấu hình HMR dev build cho WXT / Plasmo / CRXJS.
- **`.gitignore` bổ sung cho Extension:** `dist/`, `.output/`, `.wxt/`, `.plasmo/`, `build/`, `web-ext-artifacts/`, `*.zip`, `*.crx`, `*.xpi`, `*.pem`, `.env*.local`, `playwright-report/`, `test-results/`, `coverage/`.
- **Biến môi trường & Secrets:** Tạo `.env.example`; lưu ý **mọi biến đóng gói vào extension đều là public trên máy user** — tuyệt đối không nhét API secret/private key vào bundle (chỉ gọi qua Backend proxy của mình hoặc OAuth PKCE).
- **Đồng bộ Manifest & Commands:**
  - Đặt `"version": "0.0.1"` đồng bộ giữa `package.json`, `manifest.json` (hoặc config sinh manifest), và `.ai/PROJECT_CONTEXT.md`.
  - Điền đủ Section 3 (`Install`, `Dev`, `Test`, `Lint`, `Typecheck`, `Build`) trong `.ai/PROJECT_CONTEXT.md`.

---

## Giai đoạn 4: Phát triển Tính năng (Iterative Development)

- **Skills kích hoạt:** `test-driven-development` (bắt buộc cho message router, storage wrapper, URL/permission matchers, DOM parsers), `ponytail` (tối giản, ưu tiên native `chrome.*`/`browser.*` APIs trước khi kéo thư viện nặng).
- **Guardrails kỹ thuật MV3:**
  - **Top-level Listeners:** Đăng ký `chrome.runtime.onInstalled`, `onMessage`, `alarms.onAlarm` đồng bộ ở top-level file Service Worker — không đặt sau `await` kẻo mất event khi worker wake up.
  - **Async `onMessage`:** Với `chrome.runtime.onMessage`, luôn `return true` khi gọi `sendResponse` bất đồng bộ (hoặc trả `Promise` chuẩn qua `webextension-polyfill`).
  - **Auth & OAuth2:** Dùng `chrome.identity.launchWebAuthFlow` (PKCE) hoặc cookie/token qua Backend proxy; lưu token vào `chrome.storage.local`/`session`, không lưu vào `localStorage` của content script (dễ bị trang host đọc nếu chung origin).
  - **Content Script Hygiene:** Dọn `MutationObserver`, event listeners và timers khi unmount/invalidate context (`chrome.runtime?.id`); tránh block main thread của trang host.
  - **UI Surface (nếu có Popup/SidePanel/Options):** Đủ states (`loading / empty / error`), không tràn chiều rộng Popup (thường ~360–420px), hỗ trợ bàn phím (`Tab`/`Esc`) và contrast WCAG AA.
- **Pitfalls hay gặp:** Giữ state in-memory trong Service Worker bị reset sau idle; dùng `chrome.tabs.executeScript` (MV2) thay `chrome.scripting.executeScript` (MV3); quên khai báo `web_accessible_resources` tối thiểu theo từng origin khiến lộ fingerprint extension.

---

## Giai đoạn 5: Kiểm thử & Verification Evidence Gate (QA & Pre-Release Verification)

- **Skills kích hoạt:** `verification-before-completion`, `systematic-debugging`, `playwright-cli`.
- **Ma trận kiểm thử:**
  - **Unit Tests (Vitest/Jest):** Test domain logic, storage migration, message router, URL matching và HTML sanitizer với mock `chrome.*` / `browser.*`.
  - **Extension E2E Tests (Playwright / Puppeteer):** Khởi chạy `chromium.launchPersistentContext` với `--load-extension=<dist>` để test thật Popup/SidePanel, Content Script tiêm vào trang mẫu, và kịch bản Service Worker ngủ đông rồi wake up bằng message/alarm; đóng session sạch sau test.
  - **Cross-Browser Smoke Test:** Kiểm tra manifest & bundle bằng `web-ext lint` (Firefox), load unpacked trên Edge và kiểm tra tương thích Safari (nếu target đa trình duyệt).
- **Security & Store Compliance Audit:**
  - Quét output build (`dist/` / `.output/`) đảm bảo không chứa `eval`, remote `<script>`, source map lộ secret hoặc unused permissions.
  - Kiểm tra `manifest.json`: `manifest_version: 3`, icons đủ kích thước (`16/32/48/128`), `host_permissions` tối thiểu.
- **Evidence Gate:** Chạy `Lint`, `Typecheck`, `Test`, `Build` **sau lần sửa cuối** và báo cáo kèm exit code + output thực tế.

---

## Giai đoạn 6: Đóng gói, Release & Triển khai (Packaging, SemVer & Deployment)

- **SemVer & Đồng bộ Manifest:**
  - Nâng version theo SemVer (`0.0.1` → `0.x.0` → `1.0.0`, dùng `-alpha`/`-beta`/`-rc`/`SNAPSHOT` nội bộ khi thử nghiệm; lưu ý `manifest.json` chỉ nhận tối đa 4 cụm số nguyên `A.B.C.D`, nên giữ `version` chuẩn số và ghi hậu tố pre-release vào `version_name` hoặc `package.json`).
  - Đồng bộ version giữa `manifest.json` (hoặc config), `package.json`, và `.ai/PROJECT_CONTEXT.md`.
- **Cập nhật tài liệu (Bắt buộc):**
  - Khi nâng **MAJOR** hoặc **MINOR**: **viết lại toàn bộ `README.md`** đúng thực trạng (tính năng, trình duyệt hỗ trợ, bảng permissions & lý do dùng, cách build/load unpacked).
  - Cập nhật `CHANGELOG.md` (Keep a Changelog) và commit theo **Conventional Commits**.
- **Đóng gói & Store Submission Checklist:**
  - Build sạch artifact: `.zip` cho **Chrome Web Store / Edge Add-ons**, `.xpi`/`.zip` + **source code archive** cho **Firefox AMO** (nếu dùng bundler/transpiler), hoặc `.crx` nội bộ; build Safari qua `xcrun safari-web-extension-converter` (nếu hỗ trợ).
  - Chuẩn bị **Store Review & Privacy Disclosure:** Single Purpose statement, giải trình chi tiết từng `permission` & `host_permission`, bảng Data Usage Disclosure, Privacy Policy URL công khai, screenshots/promo assets và tài khoản test (nếu có auth).
- **Staged Rollout & Rollback:**
  - Phát hành theo từng nấc (**Staged Rollout** trên Chrome Web Store: VD `5% → 25% → 100%`) để chặn sớm crash hàng loạt.
  - **Rollback:** Các store không cho hạ số `version`; khi lỗi nghiêm trọng, tạm dừng rollout và phát hành ngay bản `PATCH` đóng gói lại từ tag ổn định trước đó (hoặc dùng rollback feature của store nếu có).

---

## Giai đoạn 7: Vận hành, Giám sát & Bảo trì (Post-Deploy & Operations)

- **Error Reporting & Telemetry:** Bắt `error` và `unhandledrejection` trong Service Worker, Popup và Content Scripts; gửi báo lỗi về Sentry/backend (chỉ khi có opt-in/khai báo trong Privacy Policy, che sạch URL nhạy cảm, cookie và PII).
- **Theo dõi Store & Browser Updates:** Theo dõi Store Developer Dashboard (tỷ lệ gỡ cài đặt, crash reports, user reviews) và release notes của Chromium/Firefox/Safari để phát hiện sớm API deprecations hoặc thay đổi DOM trên trang mục tiêu.
- **Alerting, Rollback Triggers & Self-Learning:**
  - Kích hoạt dừng rollout / hotfix `PATCH` ngay khi error rate tăng đột biến, bị Store cảnh báo policy, hoặc Content Script gãy trên trang host chính.
  - Cập nhật modules/permissions mới vào `.ai/PROJECT_CONTEXT.md` và ghi mọi MV3 quirk, CSP pitfall hoặc lý do store reject vào `.ai/LESSONS_LEARNED.md`.

---

## Quick Gate Matrix (Tóm Tắt Nhanh)

| Giai đoạn | Skills & Tài liệu chính | Exit Gate (Điều kiện qua cổng) |
|---|---|---|
| **1. Ideation & Discovery** | `brainstorming`, `business-requirements-analyst` | Chốt browser matrix, surfaces, permissions sơ bộ; `Version: 0.0.1` trong `PROJECT_CONTEXT.md` |
| **2. Architecture & Design** | `system-design-architect`, `writing-plans`, `TASTESKILL` (0–3 / 0–14 UI) | Chốt MV3 lifecycle, typed message passing, Shadow DOM, least-privilege & CSP |
| **3. Setup & Scaffolding** | `AGENTS.md` (Section 1, 5) | Strict TS/lint sạch; không nhét secret vào bundle; sync `0.0.1` vào manifest + Section 3 |
| **4. Development** | `test-driven-development`, `ponytail` | TDD pass; top-level SW listeners, async `onMessage`, XSS sanitized & cleanup sạch |
| **5. QA & Evidence Gate** | `verification-before-completion`, `systematic-debugging`, `playwright-cli` | Unit + Playwright `--load-extension` E2E + `web-ext lint` + Build pass với output thật |
| **6. Packaging & Release** | `requesting-code-review`, `finishing-a-development-branch` | Đóng gói ZIP/XPI (+source cho AMO); privacy disclosure; `README.md` (MAJOR/MINOR) + `CHANGELOG.md` |
| **7. Post-Deploy & Ops** | `.ai/PROJECT_CONTEXT.md`, `.ai/LESSONS_LEARNED.md` | Error reporting masked PII; staged rollout 5%→100%; ghi MV3/store quirks vào `LESSONS_LEARNED.md` |
