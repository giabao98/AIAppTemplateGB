# Platform Workflow Playbooks (`.ai/workflows/`)

> 📌 **Mục đích:** Cung cấp hướng dẫn vòng đời end-to-end (từ Ý tưởng → Kiến trúc → Setup → Dev → QA → Release → Vận hành) chuyên biệt cho từng nền tảng, mở rộng trực tiếp từ khung chuẩn trong `AGENTS.md` và `.ai/AI_WORKFLOW.md`.

---

## ⚡ Quy Tắc Conditional Loading (Bắt Buộc Để Giữ Context Sạch)

1. **Chỉ đọc file `README.md` này khi Kickoff** (hoặc khi xác định nền tảng mới) để chọn đúng playbook.
2. **Chỉ nạp ĐÚNG 1–2 playbook** khớp với mục `Workflow Playbook` / `Nền tảng đích (Platform)` đã khai báo trong **`.ai/PROJECT_CONTEXT.md`**.
3. **TUYỆT ĐỐI KHÔNG đọc cả 9 playbook cùng lúc** để tránh tràn context và lẫn lộn quy tắc giữa các nền tảng.
4. Nếu có xung đột giữa playbook này và `AGENTS.md` hoặc `.ai/AI_WORKFLOW.md`, **luôn ưu tiên `AGENTS.md` và `.ai/AI_WORKFLOW.md`**.

---

## 📚 Danh Mục 9 Playbooks

| Playbook | Loại dự án / Use Case | Tech Stack tiêu biểu | Phạm vi `.ai/TASTESKILL.md` |
|---|---|---|---|
| [web-app.md](./web-app.md) | Web App (SSR/SPA/Full-stack), Landing page, Admin Dashboard | Next.js, React/Vite, Vue/Nuxt, SvelteKit, Astro | **Full: Sections 0–14 + Appendices** |
| [backend-api.md](./backend-api.md) | REST / GraphQL / gRPC API, Microservices, Queue Workers | Node (Fastify/Nest), Python (FastAPI), Go (Gin), Rust (Axum) | **Sections 0–3 only** |
| [android-app.md](./android-app.md) | Ứng dụng Android (Native hoặc Cross-platform target Android) | Kotlin + Jetpack Compose, Flutter, React Native | **Sections 0–3** *(tham chiếu 4–14 có điều chỉnh theo Material 3)* |
| [ios-app.md](./ios-app.md) | Ứng dụng iOS (Native hoặc Cross-platform target iOS) | Swift + SwiftUI, Flutter, React Native | **Sections 0–3** *(tham chiếu 4–14 có điều chỉnh theo Apple HIG)* |
| [desktop-app.md](./desktop-app.md) | Ứng dụng Desktop đa nền tảng hoặc Native OS | Electron, Tauri, Flutter Desktop, .NET WPF/MAUI, PySide/PyQt, Swift macOS | **Sections 0–3** *(nạp thêm 4–14 khi có Web/Custom UI)* |
| [cli-tool.md](./cli-tool.md) | Công cụ dòng lệnh (CLI), DevTools, Local Utilities, SDK/Thư viện | Node/TS, Python, Go, Rust, PowerShell/Bash | **Sections 0–3 only** |
| [automation-script.md](./automation-script.md) | Script tự động hóa, Crawler/Scraper, Chat Bot, ETL & Scheduled Jobs | Python, Node/TS, PowerShell, Playwright, Telegram/Discord/Slack SDK | **Sections 0–3 only** *(trừ khi có Web Dashboard kèm theo)* |
| [browser-extension.md](./browser-extension.md) | Tiện ích mở rộng trình duyệt Manifest V3 (Chrome, Edge, Firefox, Safari) | WXT, Plasmo, Vite + CRXJS, Vanilla TS/JS | **Sections 0–3** *(nạp thêm 4–14 + Appendices khi làm Popup/SidePanel/Options UI)* |
| [ai-agent-mcp.md](./ai-agent-mcp.md) | AI Agents, MCP Servers, Tool-Calling Apps & AI Plugins | MCP TS/Python SDK, Vercel AI SDK, Google ADK, LangGraph, OpenAI/Gemini APIs | **Sections 0–3 only** *(trừ khi có Chat UI / Web Dashboard kèm theo)* |

---

## 🧩 Kết Hợp Playbooks Cho Dự Án Đa Bề Mặt (Multi-Surface)

Khi một project phục vụ nhiều nền tảng trong cùng repo (monorepo) hoặc hệ thống liên kết:
- **Ghi rõ tất cả playbook áp dụng** vào dòng `Workflow Playbook` trong `.ai/PROJECT_CONTEXT.md`.
- **Chỉ nạp playbook của surface đang đụng tới** ở từng task (tối đa 1–2 file cùng lúc):
  - **Full-stack Web + API tách riêng:** `backend-api.md` + `web-app.md`.
  - **Hệ sinh thái Mobile + Backend:** `backend-api.md` + `android-app.md` và/hoặc `ios-app.md` (nạp `android-app.md` khi làm task Android, `ios-app.md` khi làm task iOS).
  - **Desktop App đồng bộ Cloud / Local Agent:** `desktop-app.md` + `backend-api.md` (hoặc `cli-tool.md` nếu đóng gói kèm CLI).
  - **Bot / Scraper có trang quản trị:** `automation-script.md` + `web-app.md` (chỉ đọc `web-app.md` khi sửa phần dashboard).
  - **Browser Extension kèm Backend API / AI:** `browser-extension.md` + `backend-api.md` (và/hoặc `ai-agent-mcp.md` nếu extension tích hợp agent/tool-calling).
  - **AI Agent / MCP Server kèm Web Chat UI / Admin Console:** `ai-agent-mcp.md` + `web-app.md` (chỉ đọc `web-app.md` và full `TASTESKILL.md` khi sửa phần giao diện).

---

## 🔗 Ánh Xạ Vòng Đời 7 Giai Đoạn ↔ `.ai/AI_WORKFLOW.md` (`Bước 0–7`) & `AGENTS.md`

Mỗi playbook gồm **7 giai đoạn vòng đời dự án (macro lifecycle)**, trong khi `.ai/AI_WORKFLOW.md` định nghĩa **vòng lặp thực thi cho từng task (`Bước 0–7`)**:

| Giai đoạn trong Playbook (Macro Lifecycle) | Ánh xạ tới `.ai/AI_WORKFLOW.md` & `AGENTS.md` |
|---|---|
| **1. Ý tưởng & Phân tích Nghiệp vụ** | `AGENTS.md` Section 0 (Kickoff 3–5 câu, init `0.0.1`) + `.ai/AI_WORKFLOW.md` **Bước 0** (Context & Skill Matching) + `AGENTS.md` Section 7 (BA Mindset) |
| **2. Thiết kế Kiến trúc & Contract** | `.ai/AI_WORKFLOW.md` **Bước 0** (Conditional `.ai/TASTESKILL.md`, `system-design-architect`) + **Bước 1** (Planning / `writing-plans`) + `AGENTS.md` Section 3–4 |
| **3. Khởi tạo & Môi trường Phát triển** | `AGENTS.md` Section 0–1 (Strict mode, init `0.0.1` sync manifest) + **`.ai/PROJECT_CONTEXT.md` Section 2–3** (Stack, Workflow Playbook, Commands chuẩn) |
| **4. Phát triển Tính năng** | `.ai/AI_WORKFLOW.md` **Bước 2** (Implementation, TDD bắt buộc, `ponytail`) + `AGENTS.md` Section 2–4 |
| **5. Kiểm thử & Verification Evidence Gate** | `.ai/AI_WORKFLOW.md` **Bước 3** (Chạy Verify commands thực tế sau sửa code cuối, `verification-before-completion`, `systematic-debugging`) |
| **6. Đóng gói, Release & Triển khai** | `.ai/AI_WORKFLOW.md` **Bước 5** (SemVer & viết lại `README.md` khi MAJOR/MINOR) + **Bước 6** (`CHANGELOG.md` & Conventional Commits) + `AGENTS.md` Section 5 |
| **7. Vận hành, Giám sát & Bảo trì** | `.ai/AI_WORKFLOW.md` **Bước 4** (Cập nhật `.ai/PROJECT_CONTEXT.md` & `.ai/LESSONS_LEARNED.md`) + **Bước 7** (Báo cáo kết quả & góc nhìn BA cho vòng lặp tiếp theo) |
