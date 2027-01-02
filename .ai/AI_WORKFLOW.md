# AI Workflow (Quy trình làm việc cho AI)

Chào AI (Cursor, Copilot, Gemini, Claude, v.v.) 👋. Khi được giao một task trong dự án này, mày PHẢI tuân thủ các bước sau đây một cách nghiêm ngặt:

## Bước 0: Đọc Context, Bộ Nhớ & Chọn Skill

1. Đọc **`.ai/PROJECT_CONTEXT.md`** để hiểu domain, tech stack, commands chuẩn, database schema, và cấu trúc hiện tại.
2. Đọc **`.ai/LESSONS_LEARNED.md`** để nắm các bẫy kỹ thuật và bài học từ các task trước.
3. Nếu chưa nắm rules → đọc **`AGENTS.md`** (source of truth; luôn ưu tiên cao hơn nếu có xung đột với skill chung).
4. **Conditional Loading cho `.ai/TASTESKILL.md`:**
   - Mặc định chỉ đọc **Sections 0–3** (~80 dòng đầu) cho các task kiến trúc chung, backend, API hoặc CLI.
   - Chỉ đọc **Sections 4–14 & Appendices** khi làm **Frontend UI, landing pages, visual components, hoặc redesign**.
5. **Platform Workflow Playbook (`.ai/workflows/`) — Conditional Loading:**
   - Khi Kickoff (hoặc chưa khai báo `Workflow Playbook`), đọc **`.ai/workflows/README.md`** để chọn đúng playbook cho nền tảng dự án.
   - Sau Kickoff, **CHỈ** load playbook khớp với trường `Workflow Playbook` trong `.ai/PROJECT_CONTEXT.md` (`web-app.md`, `backend-api.md`, `android-app.md`, `ios-app.md`, `desktop-app.md`, `cli-tool.md`, `automation-script.md`, `browser-extension.md`, hoặc `ai-agent-mcp.md`).
6. Tìm kiếm trong codebase xem có components/services/modules liên quan không (`Ctrl+Shift+F` hoặc tool search).
   - **Graphify (Opt-in cho repo vừa/lớn):** Nếu project có dùng Graphify (`graphify-out/GRAPH_REPORT.md` đã tồn tại hoặc Graphify MCP đang bật), ưu tiên đọc `GRAPH_REPORT.md` / query đồ thị tri thức (`query` / `path` / `explain`) trước khi grep raw files để nắm call-graph, god nodes và impact radius với ít token hơn.
7. **Quy tắc hỏi & Skill Matching:**
   - **Khởi tạo dự án mới (Kickoff):** Đọc **`.ai/KICKOFF_QUESTIONS.md`** và thực hiện phỏng vấn trắc nghiệm có lựa chọn **"Khác"** (để user tự trả lời nếu không khớp đáp án gợi ý; bỏ qua câu đã rõ từ prompt hoặc `init-project.ps1 -Platform`) theo `AGENTS.md` Section 0 trước khi viết code, và **BẮT BUỘC** đặt version khởi tạo là `0.0.1` trong `.ai/PROJECT_CONTEXT.md` + version manifest của tech stack (`package.json`, `pyproject.toml`, `pubspec.yaml`, `Cargo.toml`, hoặc file `VERSION` ở root).
   - **Task thường nhưng yêu cầu mơ hồ:** Hỏi lại user **đúng 1 câu**, không hỏi dồn nhiều câu.
   - **Skill Matching:** Đối chiếu task với **Skill Routing Map** bên dưới; nếu khớp, mở và tuân thủ `SKILL.md` tương ứng trong `.agents/skills/` (nhưng `AGENTS.md` luôn thắng nếu có xung đột).

### 🧭 Skill Routing Map (`.agents/skills/`)

| Pha / Trigger | Skills cần load & áp dụng |
|---|---|
| **Kickoff / Requirements / Architecture** | `brainstorming`, `business-requirements-analyst`, `system-design-architect` |
| **Planning & Isolation** | `writing-plans`, `using-git-worktrees` |
| **Implementation** | `test-driven-development` *(bắt buộc cho logic/bugfix bất cứ khi nào project có test runner)*, `ponytail`, `executing-plans`, `subagent-driven-development`, `dispatching-parallel-agents` |
| **Debugging / Bugfix** | `systematic-debugging` |
| **Verification** | `verification-before-completion` |
| **Review & Branch Finish** | `requesting-code-review`, `receiving-code-review`, `ponytail-review`, `finishing-a-development-branch` |
| **Codebase Mapping (Opt-in, repo >50–100 files / nhiều PDF-spec)** | `graphify` *(cài ngoài: `uv tool install graphifyy`, bổ trợ không thay thế `PROJECT_CONTEXT.md`)* |

## Bước 1: Phân Tích & Kế Hoạch (Planning)

1. Xác định rõ: cần tạo file mới nào, sửa file nào, xóa file nào.
2. Kiểm tra xem đã có logic/module tương tự chưa để tái sử dụng.
3. Lên plan ngắn gọn (3–5 bullets) hoặc dùng `writing-plans` cho task nhiều bước / logic phức tạp trước khi viết code.

## Bước 2: Viết Code (Implementation)

1. Tuân thủ **Tech Stack** và **`AGENTS.md`** về conventions.
2. Áp dụng pattern phù hợp (VD: Service Layer, MVC, Clean Architecture) tùy theo convention của tech stack đang dùng.
3. **TDD bắt buộc (`test-driven-development`):** Khi implement logic nghiệp vụ hoặc sửa bug và project có test runner, **BẮT BUỘC** viết test fail trước → viết code tối thiểu để pass → refactor.

## Bước 3: Verify & Evidence Gate

> 🛡️ Tuân thủ nguyên tắc **Evidence Before Assertions** (`verification-before-completion`): KHÔNG BAO GIỜ tuyên bố pass/xong khi chưa có kết quả chạy lệnh mới nhất.

1. Chạy bộ lệnh verify chuẩn của project được khai báo trong **`.ai/PROJECT_CONTEXT.md`** (ví dụ: `Lint`, `Typecheck`, `Test`, `Build`) **SAU lần sửa code cuối cùng**.
2. Kiểm tra trực tiếp exit code và output thật của từng lệnh.
3. Nếu có lỗi, sửa triệt để và chạy lại toàn bộ lệnh verify bị ảnh hưởng cho đến khi pass sạch.
4. Nếu môi trường không có terminal hoặc thiếu runner tự động, phải ghi rõ lệnh nào đã chạy và lệnh nào chưa kiểm chứng được — tuyệt đối không suy đoán là đã pass.

## Bước 4: Cập Nhật Bộ Nhớ AI (Self-Learning & Context Update)

> ⚠️ **BẮT BUỘC:** Trước khi hoàn thành task, AI phải thực hiện cập nhật bộ nhớ dự án:

1. **Cập nhật `.ai/PROJECT_CONTEXT.md`**: Thêm các module, API endpoints mới, DB models mới, hoặc Screens/Pages mới vừa tạo.
2. **Cập nhật `.ai/LESSONS_LEARNED.md`** (chỉ khi cần):
   - Nếu gặp bug lạ / bẫy thư viện mà AI không thể biết từ code → Ghi vào *Bẫy Kỹ Thuật*.
   - Nếu được User sửa lưng / uốn nắn quy tắc mới → Ghi vào *Quy Tắc User Đã Chốt*.
   - **Consolidate**: Nếu file dài quá → gộp entries liên quan, xóa entries đã outdated.

## Bước 5: Quản Lý Version (SemVer) & Viết Lại README.md

Sau khi hoàn thành implement, verify và cập nhật bộ nhớ AI, kiểm tra xem thay đổi lần này có làm thay đổi phiên bản project hay không và tuân thủ **Semantic Versioning (SemVer)**:

1. **Quy tắc nâng Version:**
   - **Khởi tạo (`0.0.1`):** Mọi project mới init từ template luôn bắt đầu tại `0.0.1`.
   - **`MAJOR (X.0.0)`:** Thay đổi lớn hoặc *breaking change* làm hỏng tương thích ngược với bản cũ (ví dụ: `1.2.3 → 2.0.0`).
   - **`MINOR (x.Y.0)`:** Thêm tính năng mới nhưng vẫn giữ tương thích ngược (ví dụ: `1.2.3 → 1.3.0`).
   - **`PATCH (x.y.Z)`:** Vá lỗi nhỏ, hotfix hoặc tối ưu không ảnh hưởng tính năng/API hiện có (ví dụ: `1.2.3 → 1.2.4`).
   - **`Pre-release / build`:** Giai đoạn thử nghiệm trước khi chốt bản ổn định `1.0.0` có thể gắn hậu tố `-alpha`, `-beta`, `-rc`, hoặc `SNAPSHOT` (ví dụ: `0.2.0-beta.1`, `1.0.0-rc.1`).
2. **Quy tắc viết lại `README.md` (BẮT BUỘC):**
   - Mỗi khi nâng **MAJOR** hoặc **MINOR**, **BẮT BUỘC** viết lại toàn bộ `README.md` cho khớp hoàn toàn với thực trạng hiện tại của project:
     - Tổng quan & **version hiện tại**.
     - **Tính năng hiện có** (loại bỏ mô tả cũ/đã bỏ, bổ sung tính năng mới).
     - **Kiến trúc & cấu trúc thư mục** thực tế.
     - **Tech stack** đang sử dụng.
     - **Hướng dẫn cài đặt & chạy** (setup, env, build, test, run) có thể chạy được ngay.
3. **Đồng bộ Version:**
   - Giữ version luôn đồng bộ giữa `.ai/PROJECT_CONTEXT.md` (Section 1) và version manifest của tech stack (`package.json`, `pyproject.toml`, `pubspec.yaml`, `Cargo.toml`, hoặc `VERSION`).

## Bước 6: Commit & Cập Nhật `CHANGELOG.md`

1. **Cập nhật `CHANGELOG.md`** (cho thay đổi hướng người dùng hoặc khi nâng version):
   - Ghi thay đổi vào mục `## [Unreleased]` (hoặc chuyển sang heading SemVer tương ứng `## [x.y.z] - YYYY-MM-DD` khi release/bump version) theo chuẩn Keep a Changelog (`Added`, `Changed`, `Deprecated`, `Removed`, `Fixed`, `Security`).
2. **Review & Conventional Commits** (chỉ commit khi user yêu cầu hoặc workflow cho phép):
   - Trước khi merge/commit lớn, cân nhắc chạy review (`requesting-code-review`, `ponytail-review`) và chốt nhánh (`finishing-a-development-branch`).
   - Dùng chuẩn **Conventional Commits** với các prefix hợp lệ: `feat`, `fix`, `docs`, `refactor`, `test`, `chore`, `style` (ví dụ: `feat(auth): add session refresh`, `fix(billing): prevent duplicate invoice`).

## Bước 7: Báo Cáo Kết Quả

Trả lời ngắn gọn với đầy đủ các mục sau:
- ✅ **Đã làm gì:** Tóm tắt thay đổi theo file/module.
- 🧪 **Bằng chứng verify:** Các lệnh đã chạy sau lần sửa cuối và kết quả/exit code thực tế (hoặc nêu rõ phần chưa có runner).
- 🧠 **Cập nhật bộ nhớ AI:** Trạng thái cập nhật `.ai/PROJECT_CONTEXT.md` & `.ai/LESSONS_LEARNED.md`.
- 🏷️ **Version & README:** Version hiện tại / vừa nâng (`MAJOR`/`MINOR`/`PATCH` hoặc giữ nguyên) và xác nhận đã viết lại `README.md` hay chưa.
- 📝 **Commit & `CHANGELOG.md`:** Trạng thái cập nhật `CHANGELOG.md` và commit message (theo Conventional Commits) / hash nếu đã commit.
- 💡 **Góc nhìn BA:** Phản biện / Đề xuất cải thiện nghiệp vụ, edge cases hoặc kiến trúc.
- ⚠️ **Cần review thủ công:** Điểm nào user cần kiểm tra hoặc chạy tay (nếu có).
