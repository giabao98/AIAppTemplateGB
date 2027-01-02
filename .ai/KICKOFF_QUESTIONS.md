# Bộ Câu Hỏi Phỏng Vấn Khởi Tạo Dự Án Mới (Kickoff Quiz)

> 📌 **Mục đích:** Chuẩn hóa buổi phỏng vấn khi khởi tạo dự án mới từ template theo dạng **trắc nghiệm nhanh**, luôn có lựa chọn **"Khác"** để user tự nhập nếu không khớp các gợi ý sẵn có.

---

## ⚡ Quy Tắc Phỏng Vấn Trắc Nghiệm Thông Minh

1. **Conditional Loading (Bắt buộc):** **CHỈ đọc file này khi Khởi tạo dự án mới (New Project Kickoff)**. Không nạp file này trong các task code/fix bug thường ngày để giữ context sạch.
2. **Ưu tiên UI tương tác hoặc form gọn:**
   - Nếu AI / IDE hỗ trợ tool hỏi trắc nghiệm tương tác (như `ask_question`), **ưu tiên dùng UI trắc nghiệm** và luôn kèm lựa chọn **Khác**.
   - Nếu giao tiếp qua chat văn bản, trình bày gọn bộ câu hỏi để user trả lời nhanh trong 1 tin nhắn (ví dụ: `1A, 2A, 3C, 4C, 5B, 6D+F, 7B` hoặc ghi chi tiết ngay sau mục **Khác**).
3. **Bỏ qua câu đã rõ:** Nếu user đã cung cấp sẵn thông tin trong prompt ban đầu hoặc đã chạy `scripts/init-project.ps1 -Platform ...` (khiến `Nền tảng đích (Platform)` và `Workflow Playbook` đã được điền sẵn trong `.ai/PROJECT_CONTEXT.md`), **bỏ qua các câu đã rõ** và chỉ hỏi những câu còn thiếu.
4. **Luôn có đường thoát "Khác":** Mọi câu hỏi đều bắt buộc giữ nguyên lựa chọn cuối là **Khác** để user tự mô tả khi bài toán có yêu cầu đặc thù.

---

## 📋 Bộ 7 Câu Hỏi Trắc Nghiệm Chuẩn

### 1. Loại hình sản phẩm / Nền tảng đích *(chọn 1 hoặc nhiều)*

Ánh xạ trực tiếp sang **9 platform playbooks** trong `.ai/workflows/`:

- **A.** Web App → `.ai/workflows/web-app.md`
- **B.** Backend API / Microservice / Worker → `.ai/workflows/backend-api.md`
- **C.** Android App → `.ai/workflows/android-app.md`
- **D.** iOS App → `.ai/workflows/ios-app.md`
- **E.** Desktop App → `.ai/workflows/desktop-app.md`
- **F.** CLI Tool / DevTools / SDK → `.ai/workflows/cli-tool.md`
- **G.** Automation Script / Crawler / Bot / Scheduled Job → `.ai/workflows/automation-script.md`
- **H.** Browser Extension MV3 → `.ai/workflows/browser-extension.md`
- **I.** AI Agent / MCP Server / AI Plugin → `.ai/workflows/ai-agent-mcp.md`
- **J. Khác:** *(tự ghi rõ nền tảng / loại hình)*

### 2. Tech Stack chính *(Ngôn ngữ & Framework)*

- **A.** TypeScript + Next.js / React (Vite)
- **B.** TypeScript + Node.js (Fastify / NestJS / Express)
- **C.** Python (FastAPI / Django / Script / Playwright)
- **D.** Go (Gin / Fiber / CLI) hoặc Rust (Axum / Tauri / CLI)
- **E.** Flutter / Dart (Mobile / Desktop / Web)
- **F.** Kotlin (Jetpack Compose) / Swift (SwiftUI)
- **G.** Electron / Tauri (Desktop) hoặc WXT / Plasmo (Extension)
- **H. Khác:** *(tự ghi rõ ngôn ngữ & framework)*

### 3. Lưu trữ dữ liệu & Database

- **A.** Không cần DB (stateless / file / JSON cục bộ)
- **B.** SQLite (local / embedded / single-node)
- **C.** PostgreSQL (Prisma / Drizzle / SQLAlchemy / GORM)
- **D.** Managed BaaS (Supabase / Firebase — DB + Auth + Realtime)
- **E.** MongoDB / Redis / Vector DB
- **F. Khác:** *(tự ghi rõ)*

### 4. Mô hình người dùng & Phân quyền *(Users & Auth)*

- **A.** Cá nhân / nội bộ — không cần đăng nhập
- **B.** 1 role người dùng (Email/Password hoặc OAuth cơ bản)
- **C.** Đa vai trò RBAC (VD: Guest / User / Admin)
- **D.** Multi-tenant / Team Workspace (Owner / Admin / Member)
- **E. Khác:** *(tự ghi rõ roles & cơ chế auth)*

### 5. Mức độ mục tiêu & Phạm vi ban đầu *(Stage / Scope)*

- **A.** Prototype / POC nhanh (ưu tiên tốc độ, tối giản boilerplate)
- **B.** MVP cho người dùng thật đầu tiên (cân bằng tốc độ & độ ổn định)
- **C.** Production-grade / Dài hạn (kiến trúc chuẩn, CI/CD, observability)
- **D. Khác:** *(tự ghi rõ)*

### 6. Yêu cầu kỹ thuật đặc biệt *(có thể chọn nhiều)*

- **A.** Không có yêu cầu đặc biệt (luồng tiêu chuẩn)
- **B.** Realtime (WebSocket / SSE / Live sync)
- **C.** Offline-first / Local-first sync
- **D.** Đa ngôn ngữ i18n (VD: VI / EN / JA)
- **E.** Bảo mật nâng cao (E2E encryption, SSO, Audit log, Sandboxing)
- **F.** Tích hợp AI/LLM, Payment hoặc Third-party API
- **G. Khác:** *(tự ghi rõ)*

### 7. Kênh triển khai / Phân phối dự kiến *(Deployment Target)*

- **A.** Chạy local trên máy cá nhân
- **B.** Cloud PaaS (Vercel / Cloudflare / Netlify / Railway / Render)
- **C.** VPS / Docker / Kubernetes (self-hosted)
- **D.** Store / Registry (Google Play, App Store, Chrome Web Store, npm, PyPI, GitHub Releases)
- **E.** Scheduler / CI (Task Scheduler, LaunchAgent, systemd/cron, GitHub Actions)
- **F. Khác:** *(tự ghi rõ)*

---

## 🎯 Đầu Ra Bắt Buộc Sau Khi User Trả Lời

Ngay sau khi user chốt đáp án (trước khi sinh code boilerplate), AI **BẮT BUỘC** thực hiện đủ các bước sau:

1. **Cập nhật `.ai/PROJECT_CONTEXT.md`:**
   - **Section 1 (`Thông Tin Project`):** Điền tên project, mô tả ngắn, target users, `Tech stage`, và đặt `Version: 0.0.1` (đồng bộ cùng manifest version của stack như `package.json`, `pyproject.toml`, `pubspec.yaml`, `Cargo.toml`, hoặc `VERSION`).
   - **Section 2 (`Tech Stack`):** Điền đầy đủ `Nền tảng đích (Platform)`, `Workflow Playbook` (theo đúng đường dẫn `.ai/workflows/<playbook>.md`), `Ngôn ngữ`, `Framework chính`, `Database & ORM`, `State Management`, `Styling / UI Component`.
   - **Section 3 (`Commands Chuẩn`):** Điền sẵn các lệnh `Install`, `Dev`, `Test`, `Lint`, `Typecheck`, `Build` phù hợp với stack đã chọn.
2. **Cập nhật `.gitignore`:** Đảm bảo không commit secrets (`.env*`), dependencies, build artifacts, logs/cache của stack mới.
3. **Nạp đúng Playbook:** Đọc đúng file `.ai/workflows/<playbook>.md` (tối đa 1–2 file nếu là dự án đa bề mặt) cùng phạm vi `.ai/TASTESKILL.md` tương ứng.
4. **Setup Boilerplate:** Tiến hành khởi tạo cấu trúc thư mục, manifest (`0.0.1`), strict mode config, và test runner theo đúng playbook đã nạp.
