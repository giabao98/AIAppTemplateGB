# Workflow Playbook: Backend API & Service

> **Phạm vi (Scope):** Áp dụng cho **REST, GraphQL, gRPC, và Background Worker/Queue services** dùng **Node.js (Fastify/NestJS), Python (FastAPI), Go (Gin), Rust (Axum)**.
> **Precedence & Conditional Loading:** `AGENTS.md` và `.ai/AI_WORKFLOW.md` là luật gốc; playbook này bổ sung quy trình và checklist chuyên biệt cho backend. Chỉ đọc file này khi `.ai/PROJECT_CONTEXT.md` khai báo `Workflow Playbook: .ai/workflows/backend-api.md`. Với `.ai/TASTESKILL.md`: **CHỈ đọc Sections 0–3** (~80 dòng đầu), **TUYỆT ĐỐI KHÔNG** load Sections 4–14 (UI).

---

## Giai đoạn 1: Ý tưởng & Phân tích Nghiệp vụ (Ideation & Discovery)

- **Skills kích hoạt:** `brainstorming`, `business-requirements-analyst`.
- **Phỏng vấn Kickoff (3–5 câu theo `AGENTS.md` Section 0):**
  1. **Protocol & Stack:** REST/OpenAPI, GraphQL, hay gRPC? Dùng stack nào (Fastify/NestJS, FastAPI, Gin, Axum)?
  2. **Database & Async Worker:** PostgreSQL/MySQL/MongoDB? Có cần Redis cache hoặc queue (BullMQ, Celery, Kafka, NATS) cho job bất đồng bộ không?
  3. **Auth & Multi-tenancy:** Cơ chế xác thực (JWT, OAuth2, API Key, mTLS)? Phân quyền RBAC/ABAC hay cô lập dữ liệu theo tenant?
  4. **SLA, Idempotency & Compliance:** Yêu cầu throughput/latency (p95), idempotency cho thanh toán/webhook, hay audit log/PII compliance?
- **Chốt MVP & Khởi tạo State:**
  - Xác định bounded contexts, core endpoints, failure modes và acceptance criteria vào spec.
  - Điền Section 1 & 2 của `.ai/PROJECT_CONTEXT.md`, bắt buộc đặt **`Version: 0.0.1`**.

---

## Giai đoạn 2: Thiết kế Kiến trúc & Contract (Architecture & Design)

- **Skills kích hoạt:** `system-design-architect`, `writing-plans`, `.ai/TASTESKILL.md` (**Sections 0–3 only**).
- **Schema-First Contract:**
  - Định nghĩa **OpenAPI 3.1 / GraphQL SDL / Protobuf** trước khi code; chốt API versioning (`/api/v1/...`), cursor/offset pagination và error format chuẩn (`RFC 7807 Problem Details`).
- **Clean / Layered Architecture:**
  - Tách biệt nghiêm ngặt: **Transport/Controller** (parse/validate input, map HTTP/gRPC status) → **Service/UseCase** (business logic, transactions) → **Repository/Gateway** (DB, Redis, external APIs).
  - Tuyệt đối không viết SQL/ORM query trực tiếp trong controller/route handler.
- **Database, Caching & Security Design:**
  - Thiết kế ERD, foreign keys, composite indexes cho query trọng yếu, soft-delete & audit columns (`created_at`, `updated_at`).
  - Thiết kế AuthN/AuthZ middleware, rate-limiting (token bucket/sliding window trên Redis), **Idempotency-Key** cho mutation quan trọng, timeout & retry/circuit-breaker cho downstream calls.
  - **Blueprint chuẩn:**
    - `src/api/` hoặc `internal/handler/` (routes, DTO validation, middleware)
    - `src/services/` hoặc `internal/usecase/` (domain/business logic)
    - `src/repositories/` (DB queries, cache adapters) & `src/models/` (entities/schemas)
    - `migrations/`, `scripts/` & `tests/` (`unit/`, `integration/`, `contract/`)

---

## Giai đoạn 3: Khởi tạo & Môi trường Phát triển (Setup & Scaffolding)

- **Toolchain & Strict Mode:**
  - Node/TS (`strict: true`, ESLint, Prettier), Python (`ruff`, `mypy --strict`, `pydantic`), Go (`golangci-lint`, `go vet`), Rust (`cargo clippy -- -D warnings`, `rustfmt`).
  - Thiết lập `docker-compose.yml` local cho PostgreSQL/Redis và skeleton endpoints `/healthz` + `/readyz`.
- **`.gitignore` bổ sung cho Backend:** `.venv/`, `__pycache__/`, `dist/`, `target/`, `bin/`, `.env`, `*.pem`, `*.key`, `coverage/`, `.pytest_cache/`, `tmp/`.
- **Biến môi trường & Secrets:**
  - Tạo `.env.example` đầy đủ keys (`PORT`, `DATABASE_URL`, `REDIS_URL`, `JWT_SECRET`, `LOG_LEVEL`); validate env schema ngay lúc startup (**fail-fast** nếu thiếu).
  - Tuyệt đối không commit private keys, API tokens hay seed password production.
- **Đồng bộ Manifest & Commands:**
  - Đặt version **`0.0.1`** trong manifest (`package.json`, `pyproject.toml`, `Cargo.toml`, hoặc file `VERSION` cho Go) khớp `.ai/PROJECT_CONTEXT.md`.
  - Điền đủ Section 3 Commands (`Install`, `Dev`, `Test`, `Lint`, `Typecheck`, `Build`) và cấu hình migration tool (Prisma/Drizzle, Alembic, Goose/Atlas, SQLx).

---

## Giai đoạn 4: Phát triển Tính năng (Iterative Development)

- **Skills kích hoạt:** `test-driven-development` (bắt buộc cho services, validators, repositories, auth), `ponytail` (giữ code tối giản, tránh over-engineering/abstraction sớm).
- **Engineering Guardrails (Backend):**
  - **Input & Boundary Validation:** Validate toàn bộ body/query/params ở transport layer (Zod, Pydantic, go-playground/validator, serde); từ chối payload quá cỡ hoặc unknown fields.
  - **Database & Migration Discipline:** Dùng parameterized queries (chống SQLi), transaction cho multi-step writes, tránh N+1 queries (eager loading/dataloader), giới hạn connection pool. Mọi thay đổi schema phải qua migration file có thứ tự; không sửa tay migration đã chạy trên staging/prod.
  - **Resilience & Graceful Shutdown:** Đặt timeout cho mọi HTTP/DB call; worker queue phải idempotent và đẩy lỗi quá số lần retry vào Dead-Letter Queue (DLQ); bắt `SIGTERM`/`SIGINT` để drain in-flight requests và đóng DB pool sạch.
  - **Error & Logging Hygiene:** Map domain error sang HTTP/gRPC code rõ ràng; không trả stack trace/SQL raw ra client; mask PII/Authorization header trong log.
- **Pitfalls hay gặp:** Thiếu timeout khi gọi API thứ 3; quên index cột `WHERE`/`JOIN`/`ORDER BY`; dùng in-memory rate-limit/lock khi chạy multi-replica (phải dùng Redis/DB lock).

---

## Giai đoạn 5: Kiểm thử & Verification Evidence Gate (QA & Pre-Release Verification)

- **Skills kích hoạt:** `verification-before-completion`, `systematic-debugging` (khi debug race condition, flaky test, deadlock).
- **Ma trận kiểm thử:**
  - **Unit Tests:** Mock repository/external client để test thuần business logic, idempotency, state transition và error mapping.
  - **Integration Tests:** Chạy với DB/Redis thật (Docker/Testcontainers); test migration up/down, transaction rollback và concurrency.
  - **Contract Tests:** Verify request/response/status code khớp OpenAPI 3.1, GraphQL SDL hoặc Protobuf schema (không break consumer).
  - **Load & Resilience Tests:** Chạy smoke load test (`k6`, `locust`, `wrk`) đo latency p95/p99, error rate và verify rate-limiter/timeout hoạt động đúng.
- **Checklist Security & Performance:**
  - Kiểm tra AuthZ bypass (IDOR / Broken Object Level Authorization), CORS whitelist, secret scan (`gitleaks`), dependency vulnerability (`npm audit` / `pip-audit` / `govulncheck` / `cargo audit`).
  - Chạy `EXPLAIN ANALYZE` cho query nặng và kiểm tra connection/memory leak dưới tải.
- **Evidence Gate:** Chạy sạch `Lint`, `Typecheck`, `Test`, `Build` **sau lần sửa cuối**; chỉ báo xong kèm output & exit code thực tế.

---

## Giai đoạn 6: Đóng gói, Release & Triển khai (Packaging, SemVer & Deployment)

- **Quản lý SemVer:**
  - Nâng version theo SemVer (`0.0.1` → `0.x.0` cho endpoint/tính năng mới, `MAJOR` khi breaking contract, `1.0.0` cho production; dùng `-alpha`, `-beta`, `-rc`, `SNAPSHOT` khi pre-release).
  - Đồng bộ version giữa manifest (`package.json` / `pyproject.toml` / `Cargo.toml` / `VERSION`) và `.ai/PROJECT_CONTEXT.md`.
- **Cập nhật tài liệu (Bắt buộc):**
  - Khi nâng **MAJOR** hoặc **MINOR**: **viết lại toàn bộ `README.md`** đúng thực trạng (kiến trúc, version, endpoints chính, env vars, lệnh migrate/test/run).
  - Cập nhật `CHANGELOG.md` (ghi rõ *Breaking Changes* nếu có) và commit theo **Conventional Commits** (`feat(api): ...`, `fix(db): ...`).
- **Docker, Zero-Downtime Migration & Deploy:**
  - **Multi-stage Docker:** Build image tối giản (`distroless`/`alpine`), chạy bằng **non-root user**, khai báo `HEALTHCHECK`, không đóng gói devDependencies hoặc `.env`.
  - **Zero-Downtime Migration (Expand-and-Contract):** Thêm cột/bảng nullable trước → deploy app mới → backfill dữ liệu → xóa cột cũ ở release kế tiếp.
  - **Rolling / Blue-Green Deploy:** CI build & push image gắn tag SemVer + git SHA; chuyển traffic chỉ khi `/readyz` pass; giữ sẵn image ổn định và DB backup để rollback ngay.

---

## Giai đoạn 7: Vận hành, Giám sát & Bảo trì (Post-Deploy & Operations)

- **Observability (Logs, Metrics, Tracing):**
  - **Structured JSON Logs:** Luôn kèm `timestamp`, `level`, `service`, `version`, `request_id`/`trace_id`; tự động ẩn secrets, cookies và PII.
  - **Metrics & Healthchecks:** Duy trì `/healthz` (liveness) và `/readyz` (kiểm tra kết nối DB/Redis); thu thập Prometheus/OpenTelemetry (RED metrics: Rate, Errors, Duration p95/p99 + DB pool saturation + queue depth).
- **Alerting & Rollback Triggers:**
  - Cảnh báo Slack/Telegram/PagerDuty khi 5xx > 1%, p95 latency vượt SLA, DB connection pool > 85%, hoặc Dead-Letter Queue (DLQ) tăng đột biến.
  - Tự động hoặc chủ động rollback container tag ngay khi healthcheck fail hoặc error budget burn quá nhanh sau release.
- **Bảo trì & Self-Learning:**
  - Cập nhật DB schema, API routes và services mới vào `.ai/PROJECT_CONTEXT.md` (Sections 4, 5, 6).
  - Định kỳ kiểm tra slow query logs, index bloat và dependency CVEs.
  - Ghi nhận bẫy migration, deadlock, timeout hoặc rule hệ thống từ production vào `.ai/LESSONS_LEARNED.md` (tổng file < 100 dòng).

---

## Quick Gate Matrix (Tóm Tắt Nhanh)

| Giai đoạn | Skills & Tài liệu chính | Exit Gate (Điều kiện qua cổng) |
|---|---|---|
| **1. Ideation & Discovery** | `brainstorming`, `business-requirements-analyst` | Chốt 3–5 câu kickoff; rõ protocol/DB/SLA; `PROJECT_CONTEXT.md` có `Version: 0.0.1` |
| **2. Architecture & Design** | `system-design-architect`, `writing-plans`, `TASTESKILL.md` (0–3) | Có OpenAPI/SDL/Proto contract; tách Controller→Service→Repo; rõ auth/rate-limit/index |
| **3. Setup & Scaffolding** | `AGENTS.md` (Section 1, 5) | Strict lint/typecheck pass; env fail-fast + `.env.example`; sync `0.0.1` + Section 3 Commands |
| **4. Development** | `test-driven-development`, `ponytail` | TDD pass cho service/repo; migration có version; có validation, timeout & graceful shutdown |
| **5. QA & Evidence Gate** | `verification-before-completion`, `systematic-debugging` | `Lint`, `Typecheck`, `Test` (Unit+Integration+Contract), `Build` pass; audit IDOR & query |
| **6. Packaging & Release** | `finishing-a-development-branch`, `requesting-code-review` | SemVer sync; viết lại `README.md` (nếu MAJOR/MINOR); Docker non-root + expand-contract deploy |
| **7. Post-Deploy & Ops** | `.ai/PROJECT_CONTEXT.md`, `.ai/LESSONS_LEARNED.md` | JSON logs + RED metrics + `/healthz`/`/readyz` chạy; có rollback trigger; cập nhật memory |
