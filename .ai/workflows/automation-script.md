# Playbook: Automation, Scraper, Bot & Scheduled Jobs (`automation-script.md`)

> 🎯 **Phạm vi:** Script tự động hóa (Python, Node.js/TS, PowerShell), crawler/scraper (Playwright, HTTP clients), chat bot (Telegram, Discord, Slack), ETL pipeline & scheduled jobs.
> ⚖️ **Thứ tự ưu tiên:** `AGENTS.md` và `.ai/AI_WORKFLOW.md` là luật gốc bắt buộc; playbook này bổ sung quy trình & checklist kỹ thuật đặc thù cho tác vụ automation.
> ⚡ **Conditional Loading:** Với `.ai/TASTESKILL.md`, chỉ đọc **Sections 0–3** (~80 dòng đầu). Chỉ nạp thêm Sections 4–14 khi dự án có kèm Web UI/admin dashboard.

---

## Giai đoạn 1: Ý tưởng & Phân tích Nghiệp vụ (Ideation & Discovery)

- **Skills:** `brainstorming`, `business-requirements-analyst`
- **Câu hỏi Kickoff đặc thù (hỏi 3–5 câu trước khi code):**
  1. **Trigger & tần suất:** Chạy thủ công, theo lịch (`cron`/Task Scheduler), hay event-driven (webhook/bot polling)?
  2. **Nguồn & đích dữ liệu:** Target website/API/chat platform là gì? Dữ liệu xuất ra đâu (DB, CSV/JSON, Google Sheet, webhook)?
  3. **Ràng buộc & tuân thủ:** Có giới hạn rate limit, auth/cookie, `robots.txt`/ToS, hay chi phí API/proxy cần kiểm soát không?
  4. **Idempotency & lỗi:** Chạy lại cùng input có được phép tạo bản ghi/tin nhắn trùng không? Khi fail cần báo qua kênh nào?
- **MVP & Init Version:**
  - Chốt luồng tối thiểu `Input → Transform/Action → Output` (chưa làm dashboard quản trị nếu chưa cần).
  - Khởi tạo **`Version: 0.0.1`** trong `.ai/PROJECT_CONTEXT.md`.

---

## Giai đoạn 2: Thiết kế Kiến trúc & Contract (Architecture & Design)

- **Skills:** `system-design-architect`, `writing-plans`, `.ai/TASTESKILL.md` (**Sections 0–3**)
- **Tách lớp rõ ràng:** `config/env` ↔ `clients/adapters` (HTTP, Playwright, Bot SDK) ↔ `pipeline/handlers` ↔ `state/storage`. Không nhét HTTP/DB call trực tiếp trong parser hay entry script.
- **Contract bắt buộc cho Automation:**
  - **Idempotency:** Dùng idempotency key / hash nội dung / upsert theo natural key để chạy lại không gây trùng dữ liệu hay spam tin nhắn.
  - **`--dry-run` mode:** Mọi script/job có side-effect (ghi DB, gửi bot message, xóa/sửa file, gọi API mutating) phải hỗ trợ `--dry-run` in ra dự kiến hành động mà không làm thay đổi thật.
  - **Exit Codes chuẩn:** `0` (thành công), `1` (lỗi cấu hình/input), `2` (lỗi runtime/network tạm thời để scheduler quyết định retry).
  - **Rate Limiting & Retry:** Giới hạn concurrency/RPS, dùng exponential backoff + jitter và đặt trần `max_retries`; **không** retry lỗi `4xx` (trừ `429` tôn trọng header `Retry-After`).
  - **Checkpointing & State Persistence:** Lưu cursor/offset/last-processed-id (SQLite, JSON state file, hoặc DB) để resume đúng chỗ nếu crash giữa chừng; ghi atomic (temp file + rename) để tránh hỏng state.
  - **Secret Management:** Token, API key, cookie, `storage_state` chỉ đọc từ env / secret store; **tuyệt đối không** hardcode hoặc commit lên Git.
- **Blueprint cấu trúc thư mục:**
  - `src/` (`config/`, `clients/`, `jobs/` hoặc `handlers/`, `state/`)
  - `tests/` + `tests/fixtures/` (HTML/JSON/bot update mẫu)
  - `.env.example`, `.gitignore`, manifest (`pyproject.toml` / `package.json` / `VERSION`)

---

## Giai đoạn 3: Khởi tạo & Môi trường Phát triển (Setup & Scaffolding)

- **Toolchain & Strict Mode:**
  - Python: `pyproject.toml` + `ruff` + `mypy` (strict) + `pytest`.
  - Node/TS: `tsconfig.json` (`strict: true`) + `eslint` + `vitest`/`jest`.
  - PowerShell: `PSScriptAnalyzer` + `Pester` (kiểm tra tương thích PowerShell 5.1 nếu chạy Windows mặc định).
- **`.gitignore` bắt buộc:** Ignore `.env`, `.env.*`, `cookies*.json`, `storage_state/`, `state/`, `data/`, `downloads/`, `logs/`, `*.sqlite`, `*.pid`, `*.lock`.
- **`.env.example`:** Khai báo đủ tên biến (giá trị mẫu rỗng/placeholder) cho bot tokens, webhook alert, proxy, concurrency, timeout, `DRY_RUN`.
- **Đồng bộ Version & Commands:**
  - Ghi `0.0.1` vào `.ai/PROJECT_CONTEXT.md` và version manifest của stack.
  - Điền đủ Section 3 (`Install`, `Dev`/`DryRun`, `Test`, `Lint`, `Typecheck`, `Build`) trong `.ai/PROJECT_CONTEXT.md`.

---

## Giai đoạn 4: Phát triển Tính năng (Iterative Development)

- **Skills bắt buộc:** `test-driven-development`, `ponytail`
- **TDD cho Automation:** Lưu HTML/JSON response hoặc bot payload mẫu vào `tests/fixtures/` → viết test fail cho parser, dedup, retry, `--dry-run` trước → code tối thiểu để pass → refactor.
- **Code tối giản (`ponytail`):** Ưu tiên thư viện chuẩn (`urllib`/`pathlib`/`sqlite3`/`Invoke-RestMethod`) trước khi kéo framework nặng; chỉ dùng Playwright khi HTTP/API thuần không lấy được dữ liệu (SPA/JS-render).
- **Guardrails theo từng loại tác vụ:**
  - **Scraper/Crawler:**
    - Ưu tiên endpoint JSON/API nội bộ hoặc thuộc tính ổn định (`data-*`, semantic tags) thay vì CSS class dễ đổi.
    - Chỉ bật Playwright khi HTTP/API thuần không lấy được dữ liệu (SPA/JS-render); đặt explicit timeout cho mọi request/navigation và luôn đóng browser/context trong `try/finally`.
  - **Chat Bot (Telegram/Discord/Slack):**
    - Phân biệt rõ long-polling (dev/internal) vs webhook (prod/serverless); luôn xác thực chữ ký webhook, whitelist `chat_id` hoặc role.
    - Tách handler command khỏi API client; tránh block event loop khi xử lý tác vụ nặng.
  - **ETL & Scheduled Jobs:**
    - Validate schema đầu vào (Pydantic/Zod) trước khi load; xử lý theo batch/transaction để fail giữa chừng không để lại dữ liệu nửa vời.
    - Dùng lockfile/PID chống chạy chồng chéo giữa hai lần trigger liên tiếp.
- **Structured Logging & Bảo mật:**
  - Log dạng JSON hoặc `key=value` có `run_id`, `job`, `stage`, `duration_ms`, `status`, `items_processed`.
  - **Mask 100% secrets, cookies, authorization headers và PII** trước khi ghi log hoặc gửi alert.

---

## Giai đoạn 5: Kiểm thử & Verification Evidence Gate (QA & Pre-Release)

- **Skills:** `verification-before-completion`, `systematic-debugging`
- **Sandboxed & Mocked Verification (trước khi chạm prod):**
  - **Unit tests:** Parser, transform, schema validation, idempotency key, backoff policy.
  - **Integration tests:** Mock HTTP (`respx`/`nock`/`msw`) hoặc sandbox channel/test DB với fixture thực tế (bao gồm case rỗng, pagination, rate limit `429`, timeout).
  - **Dry-run E2E:** Chạy thật luồng với `--dry-run` và kiểm tra exit code `0`, structured logs sạch, không sinh side-effect.
  - **Resume & Failure drill:** Giả lập ngắt giữa chừng → chạy lại kiểm tra checkpoint resume đúng và không tạo bản ghi/tin nhắn trùng.
- **Security & Evidence Gate:** Chạy `Lint`, `Typecheck`, `Test` sau lần sửa cuối; rà `git diff` đảm bảo không lộ token/cookie/session file.

---

## Giai đoạn 6: Đóng gói, Release & Triển khai (Packaging, SemVer & Deployment)

- **SemVer & Pre-release:** Tiến từ `0.0.1` → `0.x.0` (`-alpha`, `-beta`, `-rc`, `SNAPSHOT` khi thử nghiệm) → `1.0.0` khi lịch chạy & output schema ổn định. Không phá CLI flags/env vars ở bản `PATCH`/`MINOR`.
- **README.md Sync Rule (BẮT BUỘC):** Mỗi lần nâng **`MAJOR`** hoặc **`MINOR`**, viết lại toàn bộ `README.md` (biến `.env`, cách chạy `--dry-run`, lịch chạy, cấu trúc state & hướng dẫn rollback).
- **CHANGELOG & Commit:** Cập nhật `CHANGELOG.md` theo Keep a Changelog và commit theo Conventional Commits (`feat(scraper): ...`, `fix(bot): ...`).
- **Deployment Targets & Chống chạy chồng chéo:**
  - **Windows:** Task Scheduler (`StartWhenAvailable`, chặn multi-instance, redirect stdout/stderr ra log xoay vòng).
  - **macOS:** `LaunchAgent` / `launchd` `.plist` (`KeepAlive` hoặc `StartCalendarInterval`).
  - **Linux:** `systemd` service + timer (`OnCalendar`) hoặc `cron` kèm `flock` chống overlap.
  - **Cloud / CI:** GitHub Actions `schedule` (secrets trong Repo Secrets, lưu/cache state an toàn) hoặc Docker container (non-root user, pin base image + lockfile).
- **Rollback:** Giữ Git tag / Docker image / script phiên bản trước + snapshot file state/DB trước khi đổi schema; rollback bằng cách trỏ scheduler về tag/image ổn định trước đó.

---

## Giai đoạn 7: Vận hành, Giám sát & Bảo trì (Post-Deploy & Operations)

- **Dead-man's Switch & Failure Alerts:** Gửi cảnh báo tức thì qua Telegram / Email / Webhook khi job exit != `0`, vượt timeout, hoặc mất heartbeat quá lịch dự kiến (ví dụ Healthchecks.io / cronitor).
- **Log Retention & Quota Watch:** Xoay vòng log (`logrotate` hoặc rotating handler), theo dõi quota API/proxy và dung lượng thư mục `state/`/`downloads/`.
- **Anti-Breakage Maintenance:** Pin version dependency, kiểm tra định kỳ khi target đổi DOM/API, và ghi lại mọi selector quirk, rate-limit thực tế, hay bẫy scheduler OS vào **`.ai/LESSONS_LEARNED.md`**.

---

## Quick Gate Matrix

| Giai đoạn | Skills định tuyến | Exit Gate (Điều kiện qua cổng) |
|---|---|---|
| **1. Ideation & Discovery** | `brainstorming`, `business-requirements-analyst` | Rõ trigger, target, idempotency, kênh alert; init `0.0.1` trong `.ai/PROJECT_CONTEXT.md` |
| **2. Architecture & Contract** | `system-design-architect`, `writing-plans`, `TASTESKILL` (0–3) | Có thiết kế tách lớp, `--dry-run`, retry/backoff, checkpoint, secret handling |
| **3. Setup & Scaffolding** | — *(theo `AGENTS.md`)* | Strict lint/typecheck, `.gitignore` + `.env.example` đủ, sync `0.0.1` & Section 3 Commands |
| **4. Iterative Development** | `test-driven-development`, `ponytail` | Test fail→pass đủ cho parser/ETL/bot; timeout, mask secrets & dry-run chuẩn |
| **5. QA & Evidence Gate** | `verification-before-completion`, `systematic-debugging` | `Lint`, `Typecheck`, `Test`, `--dry-run` & resume drill pass với output thật |
| **6. Packaging & Deploy** | `requesting-code-review`, `finishing-a-development-branch` | Bump SemVer, viết lại `README.md` (nếu MAJOR/MINOR), `CHANGELOG.md`, deploy scheduler + rollback ready |
| **7. Operations & Maintenance** | — *(feed `.ai/LESSONS_LEARNED.md`)* | Có failure alert / dead-man's switch, log rotation, cập nhật `.ai/LESSONS_LEARNED.md` |
