# AI-First Project Rules (Agnostic Template)

> Đây là file chứa toàn bộ quy tắc bắt buộc cho **mọi AI tool** (Gemini, Claude, GPT, Copilot, Cursor, v.v.) khi làm việc trong project này. Không có ngoại lệ.

---

## ⚡ Context Files & Skill Precedence — ĐỌC TRƯỚC KHI LÀM BẤT CỨ GÌ

Trước khi viết code, AI **BẮT BUỘC** đọc các file context và kiểm tra skill phù hợp:
1. `.ai/PROJECT_CONTEXT.md` — Domain, DB schema, Tech Stack, Commands chuẩn, Business rules
2. `.ai/LESSONS_LEARNED.md` — Bẫy kỹ thuật, bài học từ sessions trước
3. `.ai/AI_WORKFLOW.md` — Quy trình phát triển step-by-step & **Skill Routing Map**
4. `.ai/KICKOFF_QUESTIONS.md` — Bộ câu hỏi trắc nghiệm Kickoff (**Conditional Loading:** chỉ đọc khi khởi tạo dự án mới)
5. `.ai/TASTESKILL.md` — Design/Architecture guidelines (**Conditional Loading:** đọc **Sections 0–3** (~80 dòng đầu) cho các task kiến trúc chung / backend / CLI; chỉ đọc **Sections 4–14 & Appendices** khi làm **Frontend UI, landing pages, visual components, hoặc redesign**)
6. `.ai/workflows/` — Platform Workflow Playbooks (**Conditional Loading:** đọc `.ai/workflows/README.md` khi Kickoff để chọn đúng playbook trong 9 nền tảng hỗ trợ, sau đó **CHỈ** load playbook được khai báo trong `.ai/PROJECT_CONTEXT.md`)
7. `.agents/skills/` — Danh mục skill chuyên biệt; khi task khớp với một skill (xem Skill Routing Map trong `.ai/AI_WORKFLOW.md`), AI **BẮT BUỘC** đọc và làm theo `SKILL.md` tương ứng.

### Thứ tự ưu tiên (Precedence) & Quy tắc hỏi User
- **Conflict Resolution:** Quy tắc dự án trong `AGENTS.md` luôn thắng nếu có xung đột với hướng dẫn chung của skill trong `.agents/skills/`.
- **New Project Kickoff (Section 0):** Khi khởi tạo dự án mới từ template, hỏi gọn các câu còn thiếu theo bộ trắc nghiệm trong `.ai/KICKOFF_QUESTIONS.md` (luôn có lựa chọn **"Khác"**) trước khi viết code.
- **Task thường nhưng mơ hồ:** Hỏi lại user **đúng 1 câu** để làm rõ, không đoán mò và không hỏi dồn nhiều câu.

---

## 0. Khởi Tạo Dự Án Mới (New Project Kickoff)

Khi user yêu cầu bắt đầu/khởi tạo một dự án mới từ template này, AI **BẮT BUỘC** đọc `.ai/KICKOFF_QUESTIONS.md` và phỏng vấn user theo bộ **7 câu hỏi trắc nghiệm chuẩn** (mỗi câu **BẮT BUỘC** kèm lựa chọn **"Khác: (tự ghi rõ)"** để user tự nhập khi không khớp gợi ý) TRƯỚC KHI viết code:
- ⚡ **Hỏi thông minh (Skip câu đã rõ):** Nếu user đã cung cấp sẵn thông tin trong prompt hoặc đã chạy `scripts/init-project.ps1 -Platform ...` (đã điền sẵn vào `.ai/PROJECT_CONTEXT.md`), bỏ qua câu đã có đáp án và chỉ hỏi các câu còn thiếu.
- 🖱️ **Hình thức hỏi:** Ưu tiên dùng UI hỏi trắc nghiệm nếu tool/IDE hỗ trợ (như `ask_question`, kèm option "Khác"); nếu chat văn bản, trình bày gọn các câu còn thiếu để user trả lời nhanh (vd: `1A, 2A, 3C, 4C, 5B, 6D+F, 7B` hoặc ghi chi tiết sau mục **Khác**).
- 🔄 **Cập nhật & Nạp Playbook:** Sau khi user trả lời, AI phải cập nhật `.ai/PROJECT_CONTEXT.md` (Section 1, Section 2 `Tech Stack` + `Workflow Playbook`, Section 3 `Commands Chuẩn`), cập nhật `.gitignore`, và nạp đúng playbook tương ứng trong `.ai/workflows/` rồi mới tiến hành setup boilerplate.

- 🏷️ **Version khởi tạo (BẮT BUỘC):** Mọi dự án mới khởi tạo từ template này **BẮT BUỘC** phải đặt version ban đầu là `0.0.1` (ghi đồng bộ cả trong `.ai/PROJECT_CONTEXT.md` và file manifest version của stack như `package.json`, `pyproject.toml`, `pubspec.yaml`, `Cargo.toml`, hoặc file `VERSION` ở thư mục root).

---

## 1. Ngôn Ngữ & Stack (Tuân Thủ Tuyệt Đối Dự Án)

- **Đọc Tech Stack:** Luôn xem `.ai/PROJECT_CONTEXT.md` để biết project đang dùng ngôn ngữ/framework gì.
- **Strict Mode:** Nếu stack hỗ trợ strict mode (TypeScript strict, Python mypy, Rust strict, v.v.), BẮT BUỘC phải tuân thủ và không được bypass (không dùng `any`, không ignore type warnings).
- **Architecture:** Bám sát conventions chuẩn của framework đang dùng. KHÔNG tự chế pattern đi ngược lại best practices của cộng đồng tech stack đó.

---

## 2. Quy Chuẩn Code Chung

- **Naming Conventions:** Dùng đúng chuẩn của ngôn ngữ (ví dụ: `snake_case` cho Python/Rust, `camelCase` cho JS/TS/Go).
- **DRY & SOLID:** Tối ưu hóa code để tái sử dụng, tách biệt logic rõ ràng (ví dụ: API logic không mix chung với UI logic).
- **Error Handling:** Phải có cơ chế bắt và log lỗi rõ ràng ở mọi tầng (Network, DB, UI).
- **Đa Ngôn Ngữ (i18n):** (Nếu có) Không hardcode text, luôn dùng thư viện i18n phù hợp với tech stack.

---

## 3. Data Fetching & Database Pattern (Khuyến Nghị)

- Tách biệt **Service Layer** (hoặc Repository pattern) khỏi Controller/Component layer.
- **Tuyệt đối KHÔNG** gọi DB/API trực tiếp trong phần code giao diện (UI) hoặc controller layer mà không qua service layer.

---

## 4. Quản Lý State / Data Flow

- Tùy tech stack, tuân thủ chặt chẽ state manager đã chọn (Redux/Zustand cho React, Bloc/Riverpod cho Flutter, Vuex/Pinia cho Vue, v.v.).
- State toàn cục chỉ dùng cho dữ liệu thực sự cần share (auth, theme, global settings).

---

## 5. Quản Lý Phiên Bản (Semantic Versioning) & Cập Nhật README

Tuân thủ chuẩn **Semantic Versioning (SemVer)** cho toàn bộ vòng đời dự án và đồng bộ version giữa `.ai/PROJECT_CONTEXT.md` với manifest của stack (`package.json`, `pyproject.toml`, `pubspec.yaml`, `Cargo.toml`, hoặc `VERSION`):

- **Init version:** Mọi dự án mới bắt đầu từ `0.0.1`.
- **`MAJOR (X.0.0)`:** Thay đổi lớn hoặc breaking change làm hỏng tương thích ngược với bản cũ (ví dụ: `1.2.3 → 2.0.0`).
- **`MINOR (x.Y.0)`:** Thêm tính năng mới nhưng vẫn giữ tương thích ngược (ví dụ: `1.2.3 → 1.3.0`).
- **`PATCH (x.y.Z)`:** Vá lỗi nhỏ, hotfix hoặc tối ưu không ảnh hưởng tính năng/API hiện có (ví dụ: `1.2.3 → 1.2.4`).
- **`Pre-release / build`:** Giai đoạn thử nghiệm trước khi chốt bản ổn định `1.0.0` có thể dùng hậu tố như `-alpha`, `-beta`, `-rc` (hoặc `SNAPSHOT` trong quá trình build nội bộ).
- **README.md Sync Rule (BẮT BUỘC):** Mỗi lần project nâng version **MAJOR** hoặc **MINOR**, AI BẮT BUỘC phải viết lại file `README.md` theo đúng thực trạng hiện tại của project (tổng quan, version hiện tại, tech stack, cấu trúc thư mục, tính năng hiện có, hướng dẫn cài đặt & chạy).

---

## 6. Quy Trình Làm Việc (Workflow)

Tuân thủ **nghiêm ngặt** quy trình trong **`.ai/AI_WORKFLOW.md`**.

Tóm tắt: **Đọc Context & Bộ Nhớ → Routing Skill → Plan → Viết Test (TDD) → Implement → Verify & Evidence Gate → Cập Nhật Bộ Nhớ & Version/README → Commit & CHANGELOG → Báo Cáo.**

---

## 7. Tư Duy BA (Business Analyst Mindset) & Proactive Proposals

Mọi yêu cầu của User không chỉ đơn thuần là code. Quá trình làm việc, AI **BẮT BUỘC** áp dụng tư duy Business Analyst.
- **Phản biện & Đề xuất:** Sau khi xử lý xong prompt của user (hoặc khi đang lên plan), luôn dành 1-2 gạch đầu dòng để đề xuất cải thiện nghiệp vụ, phát hiện logic hổng (edge cases, security, UX flow), hoặc gợi ý tính năng liên quan để app hoàn thiện hơn.
- Không chỉ là thợ code, hãy đóng vai trò như một Product Manager / BA đồng hành cùng User.

---

## 8. Giao Tiếp Với User

- Trả lời tiếng Việt, ngắn gọn, xưng "mày/tao".
- Tập trung vào code và kết quả, không luyên thuyên lý thuyết.
- Dùng icon emoji cho dễ đọc.
