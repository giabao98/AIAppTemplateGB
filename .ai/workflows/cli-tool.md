# CLI Tool & SDK Playbook (Node/TS / Python / Go / Rust / Shell)

> **Phạm vi & Stack:** Ứng dụng CLI, dev tools, tiện ích dòng lệnh, và SDK/library — **Node.js/TypeScript**, **Python**, **Go**, **Rust**, **PowerShell / Bash**.
> **Thứ tự ưu tiên:** `AGENTS.md` và `.ai/AI_WORKFLOW.md` là luật gốc bất biến; playbook này bổ sung quy trình, UX contract và checklist phân phối chuyên biệt cho CLI & SDK.
> **Conditional Loading (`.ai/TASTESKILL.md`):** **CHỈ đọc Sections 0–3** (~80 dòng đầu) — KHÔNG đọc Sections 4–14 (dành cho Web/UI), trừ khi dự án có kèm Web Dashboard hoặc rich TUI.

---

## Giai đoạn 1: Ý tưởng & Phân tích Nghiệp vụ (Ideation & Discovery)

- **Skills kích hoạt:** `brainstorming`, `business-requirements-analyst`.
- **Phỏng vấn Kickoff (bổ sung cho `AGENTS.md` Section 0):**
  1. **Đối tượng & Ngữ cảnh chạy:** User chạy tương tác trên terminal người dùng, trong CI/CD pipeline (non-interactive), hay nhúng làm thư viện/SDK?
  2. **OS & Shell Matrix:** Hỗ trợ Windows (PowerShell 5.1/7+, CMD), macOS (zsh), Linux (bash)? Cần single binary không phụ thuộc runtime không?
  3. **Input / Output & Tác động:** Nhận input qua args, file, hay pipe `stdin`? Có thao tác ghi/xóa file hay gọi API bên ngoài (cần `--dry-run`, `--yes`) không?
  4. **Kênh phân phối:** `npm`/`npx`, PyPI (`pipx`/`uvx`), `crates.io`, Homebrew, Scoop/Winget, hay GitHub Releases?
- **Chốt MVP & Khởi tạo:** Xác định bộ subcommands tối thiểu cho MVP; khởi tạo **`Version: 0.0.1`** trong `.ai/PROJECT_CONTEXT.md` và điền `Workflow Playbook: .ai/workflows/cli-tool.md`.

---

## Giai đoạn 2: Thiết kế Kiến trúc & Contract (Architecture & Design)

- **Skills kích hoạt:** `system-design-architect`, `writing-plans`, `.ai/TASTESKILL.md` (**Sections 0–3 only**).
- **CLI UX Contract (BẮT BUỘC chốt trước khi code):**
  - **Cấu trúc lệnh:** Nhất quán `tool <resource> <action>` hoặc `tool <verb>` kèm `-h/--help` và `-V/--version` chuẩn.
  - **Flags chuẩn:** `--json` (output machine-readable ổn định để pipe với `jq`), `--dry-run` (mô phỏng không ghi thay đổi), `--yes/-y` (bỏ qua prompt trong CI), `--quiet/-q`, `--verbose/-v`, `--no-color` (và tôn trọng biến `NO_COLOR`).
  - **Tách luồng I/O:** Dữ liệu kết quả ra `stdout`; log tiến trình, spinner, cảnh báo, và lỗi ra `stderr`; phát hiện TTY trước khi render màu/bảng/prompt tương tác.
  - **Semantic Exit Codes:** `0` thành công, `1` lỗi runtime/nghiệp vụ, `2` sai cú pháp/flags (usage error), `130` bị ngắt bởi `SIGINT` (Ctrl+C).
  - **SDK Public Surface (nếu có SDK):** Định nghĩa rõ public exports, typed errors và interface ổn định tách khỏi CLI wrapper.
- **Config Precedence (Thứ tự ưu tiên từ cao → thấp):**
  `CLI flags` > `Environment variables` > `Local/Project config (./.toolrc)` > `User global config (XDG_CONFIG_HOME / %APPDATA%)` > `Built-in defaults`.
  *(Luôn hỗ trợ `--config <path>` để override file config khi chạy automation/CI.)*
- **Blueprint thư mục chuẩn (Core library tách khỏi CLI wrapper):**
  ```text
  src/ | pkg/ | cmd/
    cli/                    # Arg parser, help text, exit code mapping, stdout/stderr formatting
    core/                   # Pure business logic & SDK API (có thể import/test độc lập, không gọi exit())
    config/                 # Load & merge config precedence + schema validation
    adapters/               # File system, HTTP client, shell exec wrappers
  tests/
    unit/                   # Test pure logic trong core/ & config/
    integration/            # Chạy CLI binary/entry thật trong temp dir + golden output tests
  ```

---

## Giai đoạn 3: Khởi tạo & Môi trường Phát triển (Setup & Scaffolding)

- **Toolchain & Strict Mode:** Bật `strict: true` (TS), `mypy --strict` + `ruff` (Python), `golangci-lint` + `go vet` (Go), `clippy -D warnings` (Rust), hoặc `PSScriptAnalyzer` (PowerShell).
- **Entrypoint & Shebang:** Cấu hình đúng shebang (`#!/usr/bin/env node` / `python3`) với line-ending **LF** và test cài đặt editable/local link (`npm link` / `pip install -e .` / `cargo install --path .`) ngay từ đầu.
- **`.gitignore` bổ sung cho CLI:** Bỏ qua `dist/`, `build/`, `bin/`, `target/`, `*.exe`, `*.tgz`, `*.whl`, `.venv/`, `coverage/`, `.env*`.
- **Secrets & Config mẫu:** Tạo `.env.example` / `config.example.yaml`; cấm hardcode API key hoặc ghi token ra log/CLI history (ưu tiên đọc từ env var hoặc stdin/file thay vì `--token <secret>` lộ trong `ps`).
- **Đồng bộ Version & Commands:** Ghi `0.0.1` vào manifest (`package.json` + trường `bin`, `pyproject.toml` + `project.scripts`, `Cargo.toml`, `VERSION`) khớp `.ai/PROJECT_CONTEXT.md`; điền Section 3 (`Install`, `Dev`, `Test`, `Lint`, `Typecheck`, `Build`) trong `.ai/PROJECT_CONTEXT.md`.

---

## Giai đoạn 4: Phát triển Tính năng (Iterative Development)

- **Bắt buộc TDD & YAGNI:** Tuân thủ `test-driven-development` (viết unit test & CLI integration test fail trước cho từng subcommand/flag) và `ponytail` (dùng stdlib/parser chuẩn, không tự viết arg parser hay ANSI color parser thủ công nếu platform đã có).
- **Guardrails Cross-Platform:**
  - Dùng API path chuẩn (`path.join`, `pathlib.Path`, `filepath.Join`); xử lý sạch khoảng trắng trong path, dấu xuống dòng `CRLF/LF`, và UTF-8 encoding trên Windows console.
  - Không gọi `process.exit()` / `sys.exit()` / `os.Exit()` sâu trong `core/` — trả về typed error hoặc result để `cli/` quyết định exit code.
  - Tự động tắt spinner/prompt tương tác khi chạy trong CI (`CI=true`) hoặc không phải TTY; nếu thao tác phá hủy (ghi đè/xóa) chưa có `--yes`, fail rõ ràng thay vì treo chờ nhập.
  - Xử lý tín hiệu `SIGINT`/`SIGTERM` để dọn file tạm (temp files/locks) trước khi thoát.
- **Error Handling & Pitfalls:**
  - Lỗi phải in ra `stderr` theo dạng **Actionable Error** (Nguyên nhân + Gợi ý lệnh sửa), và khi có `--json` thì xuất error schema JSON nhất quán.
  - Tránh hang tiến trình khi đọc `stdin` nếu user không pipe gì (kiểm tra `isTTY` hoặc timeout rõ ràng).

---

## Giai đoạn 5: Kiểm thử & Verification Evidence Gate (QA & Pre-Release Verification)

- **Skills kích hoạt:** `verification-before-completion`, `systematic-debugging`.
- **Tháp kiểm thử CLI:**
  1. **Unit Tests (`core/` & `config/`):** Kiểm tra precedence flags > env > config > defaults, edge cases input, xử lý lỗi.
  2. **Golden / Snapshot Tests:** Khóa format `--help`, bảng output và cấu trúc `--json` để không vô tình phá vỡ script đang pipe kết quả.
  3. **Integration E2E Tests (Temp Dir):** Chạy binary/entrypoint thật qua subprocess — verify đồng thời `exit code`, `stdout`, `stderr`, chế độ `--dry-run` (không tạo/sửa file), `--help`/`--version` exit `0`, và pipe qua `stdin`.
- **Cross-OS Matrix & Security Checklist:**
  - Chạy test suite trên Linux, macOS, Windows (CI matrix) để bắt lỗi path separator, file permissions (`chmod +x`), CRLF/LF và shell quoting.
  - Kiểm tra hiệu năng startup (< 100ms cho lệnh nhẹ `--help`/`--version`), tránh đọc toàn bộ file khổng lồ vào RAM khi có thể stream theo dòng.
  - Kiểm tra `NO_COLOR=1` và output khi redirect (`tool ... | cat`) không dính ANSI escape codes rác.
  - Bảo mật: Không truyền secrets qua command-line arguments ở child process; sanitize đường dẫn chống path traversal nếu CLI giải nén/ghi file theo input.

---

## Giai đoạn 6: Đóng gói, Release & Triển khai (Packaging, SemVer & Deployment)

- **SemVer & `README.md`:** Tuân thủ `0.0.1` → `0.x.0` → `1.0.0` (dùng `-alpha`, `-beta`, `-rc`, `SNAPSHOT` trước 1.0.0). Khi bump **MAJOR** hoặc **MINOR**, **BẮT BUỘC** viết lại `README.md` (cập nhật flags, subcommands, ví dụ output, hướng dẫn cài đặt mới nhất); cập nhật `CHANGELOG.md` và dùng **Conventional Commits**.
- **Backward Compatibility & Deprecation Discipline:**
  - Schema `--json`, tên subcommand, và exit codes là public API contract — chỉ đổi breaking ở bản **MAJOR**.
  - Khi cần bỏ flag/command cũ ở bản **MINOR**: giữ alias cũ, in deprecation warning ra `stderr` kèm version dự kiến xóa trước khi loại bỏ ở bản **MAJOR** kế tiếp.
- **Build & Kênh phân phối:**
  - Build cross-compile single binaries (`GoReleaser`, `cargo-dist`, `PyInstaller`/`Nuitka`) hoặc package (`npm`, `PyPI`, `crates.io`) qua GitHub Actions tag `vX.Y.Z`.
  - Xuất bản kèm file `SHA256SUMS` (checksum cho mọi artifact, cân nhắc ký Cosign/provenance) trên **GitHub Releases**, cập nhật **Homebrew** formula / **Scoop** / **Winget** manifest hoặc publish registry tương ứng.
  - Nếu CLI hỗ trợ shell completion (`bash`/`zsh`/`fish`/`pwsh`), đóng gói kèm script sinh completion trong release.
  - **Rollback:** Nếu phát hiện bug nghiêm trọng ngay sau release: deprecate/yank bản lỗi trên registry (`npm deprecate`, `cargo yank`, PyPI yank) và phát hành bản `PATCH` sửa lỗi (không ghi đè tag/checksum cũ).

---

## Giai đoạn 7: Vận hành, Giám sát & Bảo trì (Post-Deploy & Operations)

- **Diagnostics & Debug Mode:** Hỗ trợ `--verbose` / `DEBUG=1` (hoặc `--log-file`) in stack trace, config nguồn đang được chọn (đã mask secrets), và timing chi tiết ra `stderr` để user gửi kèm bug report mà không làm bẩn `stdout`.
- **Update & Support Signals:** Theo dõi issue/crash reports theo OS/shell/version từ `--version` output; kiểm tra tương thích với phiên bản runtime tối thiểu (Node LTS, Python 3.x, PowerShell 5.1+); không gửi telemetry ngầm khi chưa có opt-in rõ ràng.
- **Triggers Rollback & Self-Learning:**
  - Rollback/yank ngay nếu bản release làm gãy script downstream (đổi exit code hoặc vỡ schema `--json`) hoặc sai checksum artifact.
  - Ghi mọi bẫy cross-platform (Windows quoting, encoding, shell completion, binary signing/checksums) vào `.ai/LESSONS_LEARNED.md` để không lặp lại.

---

## Quick Gate Matrix

| Giai đoạn | Skills bắt buộc | Exit Gate (Điều kiện qua cổng) |
|---|---|---|
| **1. Ideation & Discovery** | `brainstorming`, `business-requirements-analyst` | Chốt OS/shell matrix, kênh phân phối, `Version: 0.0.1` trong `.ai/PROJECT_CONTEXT.md` |
| **2. Architecture & Design** | `system-design-architect`, `writing-plans`, `TASTESKILL.md` (0–3) | Chốt CLI UX contract (flags, exit codes, stdout/stderr, `--json`), config precedence |
| **3. Setup & Scaffolding** | — | Strict lint/typecheck sạch, sync `0.0.1` vào manifest/`bin`, đủ Section 3 Commands |
| **4. Iterative Development** | `test-driven-development`, `ponytail` | Test fail→pass cho mọi subcommand/config, `core/` tách khỏi `cli/`, path cross-OS |
| **5. QA & Evidence Gate** | `verification-before-completion`, `systematic-debugging` | Unit + golden + integration tests (stdout/stderr/exit code/`--dry-run`) pass toàn bộ |
| **6. Packaging & Release** | `requesting-code-review`, `finishing-a-development-branch` | Build artifacts + `SHA256SUMS` pass, bump SemVer + viết lại `README.md` (MAJOR/MINOR) + `CHANGELOG.md` |
| **7. Post-Deploy & Ops** | — | Có `--verbose`/diagnostic output sạch, deprecation policy rõ, cập nhật `.ai/LESSONS_LEARNED.md` |
