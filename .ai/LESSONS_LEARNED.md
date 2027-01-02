# Lessons Learned & Project Memory (Bộ Nhớ & Bài Học AI)

> 🧠 **File này là bộ nhớ tích lũy của AI qua từng task.**
> Mọi AI Tool (Gemini, Claude, Cursor, Copilot, Antigravity) **BẮT BUỘC** phải đọc file này khi bắt đầu session và tự động cập nhật khi học được bài học mới hoặc được User sửa lưng.

## ⚠️ Maintenance Rules (Chống Bloat)

- **Tổng file KHÔNG được vượt quá 100 dòng.** Nếu gần đạt → consolidate entries cũ.
- **Xóa entries đã outdated** (thư viện đã upgrade fix lỗi, pattern đã đổi).
- **Gộp entries liên quan** thành 1 entry rõ ràng hơn.
- Nếu một gotcha **đã được fix trong config** (jest.config, middleware, etc.) → xóa khỏi đây (code là source of truth).
- **KHÔNG ghi log task đã làm** — đó là việc của `CHANGELOG.md` và `git log`.

---

## 1. Bẫy Kỹ Thuật (Pitfalls & Gotchas)

> *Chỉ ghi lại các bẫy mà AI **không thể biết** từ code. Nếu đã fix bằng config → xóa.*

*(Chưa có entries — thêm bẫy kỹ thuật đặc thù của stack khi phát hiện trong quá trình phát triển)*

<!-- Ví dụ format khi thêm pitfall mới:
- **[Tool / Library / Module]**: Mô tả ngắn gọn nguyên nhân bẫy và cách xử lý đúng.
-->

---

## 2. Quy Tắc User Đã Chốt (User Corrections & Decisions)

> *Những quyết định kiến trúc hoặc phong cách code mà User đã chốt riêng cho dự án này.*

*(Thêm vào đây khi user sửa lưng hoặc chốt quy tắc mới)*
