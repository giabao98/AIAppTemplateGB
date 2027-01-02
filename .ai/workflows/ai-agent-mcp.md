# Playbook: AI Agent, MCP Server & Tool-Calling Apps (`ai-agent-mcp.md`)

> 🎯 **Phạm vi:** AI Agents, **MCP Servers** (Model Context Protocol), Tool-Calling Workflows & AI Plugins — dùng **MCP TypeScript/Python SDK, Vercel AI SDK, Google ADK, LangGraph, OpenAI / Gemini APIs**.
> ⚖️ **Thứ tự ưu tiên:** `AGENTS.md` và `.ai/AI_WORKFLOW.md` là luật gốc bắt buộc; playbook này bổ sung quy trình thiết kế tool contract, bảo mật prompt injection, LLM evals và triển khai chuyên biệt cho AI Agent & MCP.
> ⚡ **Conditional Loading (`.ai/TASTESKILL.md`):** **CHỈ đọc Sections 0–3** (~80 dòng đầu). Chỉ nạp thêm Sections 4–14 + Appendices khi dự án có kèm Chat UI hoặc Web Dashboard.

---

## Giai đoạn 1: Ý tưởng & Phân tích Nghiệp vụ (Ideation & Discovery)

- **Skills kích hoạt:** `brainstorming`, `business-requirements-analyst`.
- **Phỏng vấn Kickoff (3–5 câu theo `AGENTS.md` Section 0):**
  1. **Loại hình & Runtime:** Xây dựng MCP Server (cấp tools/resources cho IDE/Agent), Autonomous Agent, hay Tool-Calling pipeline trong app? Chạy local `stdio` hay remote Streamable HTTP/SSE?
  2. **Tech Stack & Model:** Dùng MCP TS/Python SDK, Vercel AI SDK, Google ADK, LangGraph hay gọi trực tiếp OpenAI/Gemini APIs? Cần hỗ trợ chuyển đổi đa model không?
  3. **Tác động của Tools & Phê duyệt:** Nhóm tools chỉ đọc (read-only) hay có thao tác ghi/phá hủy (gửi email, sửa DB, chạy lệnh, thanh toán) cần **Human-in-the-Loop (HITL)**?
  4. **Ngân sách, Độ trễ & Đánh giá:** Giới hạn latency, token cost/request và bộ tiêu chí thành công (eval dataset) cho MVP là gì?
- **Chốt MVP & Khởi tạo State:**
  - Chốt danh sách tối thiểu tools/workflows và non-goals của MVP; khởi tạo **`Version: 0.0.1`** trong `.ai/PROJECT_CONTEXT.md` kèm `Workflow Playbook: .ai/workflows/ai-agent-mcp.md`.

---

## Giai đoạn 2: Thiết kế Kiến trúc & Contract (Architecture & Design)

- **Skills kích hoạt:** `system-design-architect`, `writing-plans`, `.ai/TASTESKILL.md` (**Sections 0–3 only**).
- **Thiết kế Tool Schema & Contract (Bắt buộc chốt trước khi code):**
  - **Strict Schema:** Dùng JSON Schema strict (`additionalProperties: false`), **Zod** (TS) hoặc **Pydantic v2** (Python); viết `description` rõ mục đích, điều kiện dùng/không dùng và ví dụ tham số để LLM chọn đúng tool.
  - **Idempotent Read vs Guarded Write:** Phân tách rạch ròi:
    - *Read tools:* Idempotent, an toàn khi retry, giới hạn kích thước output (`limit`/pagination) để không tràn context window.
    - *Write/Mutating tools:* Yêu cầu `idempotency_key`, chế độ preview/dry-run khi cần, và **Human-in-the-Loop (HITL)** confirmation cho thao tác phá hủy.
  - **Actionable Tool Errors:** Khi tool lỗi (sai input, 404, quyền hạn), trả structured error (`isError: true` kèm gợi ý sửa) để Agent tự phục hồi thay vì làm sập server.
- **Bảo mật & Guardrails (Defense in Depth):**
  - **Chống Prompt Injection:** Tách biệt rạch ròi system prompt với dữ liệu untrusted từ web/file/DB/email (đóng khung/gắn nhãn dữ liệu ngoài); không cho phép nội dung từ tool output tự ý nâng quyền gọi destructive tool.
  - **Least-Privilege & Sandboxing:** Dùng credential scoped quyền tối thiểu (mặc định read-only DB/token); giới hạn path allowlist trong workspace root (chống path traversal), command allowlist và timeout/memory cap.
  - **Zero Secret/PII Leakage:** Tuyệt đối **không** log API keys, OAuth tokens, raw credentials hay PII ra `stdout`, `stderr`, hoặc trace telemetry.
  - **Loop & Budget Guard:** Đặt trần `max_steps`, `max_tool_calls`, `max_tokens` và timeout tổng cho mỗi agent run để chặn vòng lặp vô hạn.
- **Blueprint thư mục chuẩn:**
  ```text
  src/
    tools/                  # Tool JSON/Zod/Pydantic schemas & thin handlers (tách transport)
    resources/              # MCP resources & prompt templates (nếu làm MCP server)
    agents/                 # Orchestration graph, system prompts, loop guard & HITL policy
    services/               # DB/API/business logic thuần không phụ thuộc SDK LLM
    guardrails/             # Input/output sanitizers, path/command validators, PII redactor
    transports/             # stdio entrypoint, Streamable HTTP/SSE server & auth middleware
  tests/
    unit/                   # Tool validators, guardrails, sandbox & business logic (0 LLM cost)
    integration/            # Mocked LLM tool-calls & MCP protocol handshake tests
  evals/                    # Golden datasets, prompt-injection cases & scoring scripts
  ```

---

## Giai đoạn 3: Khởi tạo & Môi trường Phát triển (Setup & Scaffolding)

- **Toolchain & Strict Mode:** Bật `strict: true` + `zod` (TS), hoặc `mypy --strict` + `ruff` + `pydantic` v2 + `pytest` (Python); cài công cụ test giao thức như **MCP Inspector** (`@modelcontextprotocol/inspector`) nếu làm MCP server.
- **`.gitignore` bổ sung cho Agent/MCP:** `dist/`, `build/`, `.venv/`, `__pycache__/`, `*.egg-info/`, `.env*`, `traces/`, `eval-results/`, `logs/`, `coverage/`.
- **Biến môi trường & Secrets:** Tạo `.env.example` đủ biến cấu hình (`LLM_API_KEY`, `MCP_AUTH_TOKEN`, `SANDBOX_ROOT`, `MAX_STEPS`, `TOOL_TIMEOUT_MS`, `LOG_LEVEL`) nhưng để trống mọi secret.
- **Đồng bộ Manifest & Commands:**
  - Đặt `"version": "0.0.1"` đồng bộ giữa `package.json` / `pyproject.toml`, MCP/plugin manifest (`server.json` / `manifest.json`), và `.ai/PROJECT_CONTEXT.md`.
  - Điền đủ Section 3 (`Install`, `Dev`, `Test`, `Eval`, `Lint`, `Typecheck`, `Build`) trong `.ai/PROJECT_CONTEXT.md`.

---

## Giai đoạn 4: Phát triển Tính năng (Iterative Development)

- **Skills kích hoạt:** `test-driven-development` (bắt buộc cho tool schema validation, domain logic, guardrails, sandbox checks), `ponytail` (dùng SDK chính thức và stdlib, tránh tự chế framework orchestration phức tạp khi `tool()` loop đơn giản đã đủ).
- **Guardrails lập trình Agent & MCP:**
  - **Kỷ luật `stdio` Transport (MCP):** Khi chạy `stdio`, **TUYỆT ĐỐI không in log/banner ra `stdout`** (sẽ phá hỏng JSON-RPC stream); mọi log debug phải ghi ra `stderr` hoặc file log có rotation.
  - **Không nhận Raw Query/Shell từ LLM:** LLM chỉ truyền tham số có kiểu chặt (enum, regex, bounded int); code backend map sang parameterized SQL hoặc command allowlist an toàn.
  - **Resilience & Rate Limit:** Đặt timeout cho mọi tool call và LLM request; xử lý `429`/provider outage bằng exponential backoff + jitter và fallback/graceful error message.
  - **Sanitize & Truncate Output:** Cắt gọn payload khổng lồ trả về từ tool kèm tổng số dòng/offset; mask toàn bộ secrets/PII trước khi đẩy vào LLM context hoặc logger.
  - **Context & Prompt Hygiene:** Giữ system prompt ngắn gọn, tách ví dụ few-shot khỏi dữ liệu user; tránh nhồi toàn bộ tool schemas không liên quan khi số lượng tools lớn (ưu tiên dynamic/scoped toolset).
- **Pitfalls hay gặp:** Tool `description` mơ hồ làm LLM chọn sai tool liên tục; quên giới hạn `max_steps` gây đốt token khi tool trả lỗi mù mờ; ghi `console.log()` ra `stdout` làm gãy MCP `stdio` client.

---

## Giai đoạn 5: Kiểm thử & Verification Evidence Gate (QA & Pre-Release Verification)

- **Skills kích hoạt:** `verification-before-completion`, `systematic-debugging`.
- **Tháp kiểm thử 3 tầng bắt buộc:**
  1. **Deterministic Unit Tests:** Test từng tool handler, Pydantic/Zod validation, idempotency key, HITL approval check, path-traversal/command-injection guardrails và PII redactor (chạy nhanh, không tốn token).
  2. **Mocked Tool-Call & Protocol Integration Tests:** Mock LLM provider response / chạy MCP Inspector hoặc client-server test qua `stdio` / Streamable HTTP kiểm tra `initialize`, `list_tools`, `call_tool`, cancellation và malformed args.
  3. **Golden LLM Eval Datasets (`evals/`):** Chạy bộ test cases đại diện (happy path, ambiguous prompt, multi-step tool call, prompt injection adversarial cases) để đo **Task Accuracy**, **Tool Selection Precision**, **Latency (p50/p95)** và **Token Cost**; chốt ngưỡng pass tối thiểu trước release.
- **Security & Evidence Gate:** Rà log/traces test chắc chắn không rò API key/PII; chạy `Lint`, `Typecheck`, `Test`, `Eval` (nếu có thay đổi prompt/tool), `Build` **sau lần sửa cuối** và báo cáo kết quả thật.

---

## Giai đoạn 6: Đóng gói, Release & Triển khai (Packaging, SemVer & Deployment)

- **SemVer & `README.md` Sync Rule:**
  - Nâng version theo SemVer (`0.0.1` → `0.x.0` → `1.0.0`, dùng `-alpha`/`-beta`/`-rc`/`SNAPSHOT` khi pre-release); đồng bộ vào `package.json`/`pyproject.toml`, MCP/plugin manifest (`server.json`/`manifest.json`) và `.ai/PROJECT_CONTEXT.md`. Đổi tên tool hoặc phá vỡ input/output schema bắt buộc bump **MAJOR**.
  - Khi nâng **MAJOR** hoặc **MINOR**: **BẮT BUỘC viết lại toàn bộ `README.md`** (danh sách tools & schemas, hướng dẫn cấu hình client IDE/Agent, env vars, mô hình phân quyền/HITL). Cập nhật `CHANGELOG.md` + **Conventional Commits**.
- **Kênh đóng gói & Triển khai:**
  - **Local `stdio` Package:** Publish `npm` (`npx`) hoặc `PyPI` (`uvx`/`pipx`) kèm snippet config chuẩn cho MCP clients; smoke test lệnh khởi chạy sạch.
  - **Remote Streamable HTTP / SSE:** Đóng gói Docker multi-stage (non-root user, `HEALTHCHECK`), deploy Cloud Run / Fly.io / Vercel / Kubernetes kèm OAuth2 / Bearer token auth, CORS & TLS.
  - **MCP Registry / AI Plugin Manifest:** Kiểm tra schema manifest hợp lệ, pin version artifact và khai báo rõ permissions/scopes yêu cầu.
- **Rollback:** Pin version trong MCP client config; với remote server dùng immutable image rollback trên Cloud Run/Vercel; với package lỗi thì `npm deprecate` / PyPI yank và phát hành `PATCH` mới.

---

## Giai đoạn 7: Vận hành, Giám sát & Bảo trì (Post-Deploy & Operations)

- **Tracing, Cost & Rate-Limit Observability:** Tích hợp OpenTelemetry / Langfuse / LangSmith theo dõi trace từng agent run, tool error rate, latency p95, **token spend theo user/workflow** và lỗi **429 rate-limit** (đảm bảo đã mask PII/API keys).
- **Hallucination & Model Drift Monitoring:** Theo dõi tỷ lệ tool-call validation fail (LLM bịa tham số/tên tool), số lần chạm trần `max_steps` và chạy lại golden evals mỗi khi nâng cấp model nền (GPT/Gemini/Claude version mới).
- **Alerting, Kill Switch & Self-Learning:**
  - Thiết lập cảnh báo khi token cost tăng đột biến, loop timeout hoặc error rate vượt ngưỡng; chuẩn bị feature flag / kill switch tắt nhanh write tools khi có sự cố.
  - Cập nhật tools/prompts mới vào `.ai/PROJECT_CONTEXT.md` và ghi mọi prompt quirk, tool-selection trap hoặc injection edge case vào `.ai/LESSONS_LEARNED.md`.

---

## Quick Gate Matrix (Tóm Tắt Nhanh)

| Giai đoạn | Skills & Tài liệu chính | Exit Gate (Điều kiện qua cổng) |
|---|---|---|
| **1. Ideation & Discovery** | `brainstorming`, `business-requirements-analyst` | Rõ loại hình (MCP/Agent), transport, HITL risk & eval criteria; `Version: 0.0.1` trong `PROJECT_CONTEXT.md` |
| **2. Architecture & Design** | `system-design-architect`, `writing-plans`, `TASTESKILL.md` (0–3) | Chốt strict tool schemas, read vs guarded write, prompt-injection defense, sandbox & `max_steps` |
| **3. Setup & Scaffolding** | `AGENTS.md` (Section 1, 5) | Strict TS/Python lint sạch; MCP Inspector sẵn sàng; sync `0.0.1` manifest + Section 3 Commands |
| **4. Development** | `test-driven-development`, `ponytail` | TDD pass; không ghi `stdout` ở stdio MCP; parameterized ops; mask secrets/PII |
| **5. QA & Evidence Gate** | `verification-before-completion`, `systematic-debugging` | Unit + Mocked protocol + Golden LLM Evals (accuracy/latency/cost/injection) + Build pass thật |
| **6. Packaging & Release** | `requesting-code-review`, `finishing-a-development-branch` | SemVer sync; viết lại `README.md` (MAJOR/MINOR); `CHANGELOG.md`; stdio/HTTP/registry deploy + rollback |
| **7. Post-Deploy & Ops** | `.ai/PROJECT_CONTEXT.md`, `.ai/LESSONS_LEARNED.md` | Tracing/cost/429/hallucination monitoring hoạt động; có kill switch & cập nhật `LESSONS_LEARNED.md` |
