# Desktop App Playbook (Electron / Tauri / Native Desktop)

> **Phạm vi & Stack:** Ứng dụng Desktop đa nền tảng hoặc native — **Electron**, **Tauri**, **Flutter Desktop**, **.NET WPF / MAUI**, **PySide / PyQt**, **Swift (macOS)**.
> **Thứ tự ưu tiên:** `AGENTS.md` và `.ai/AI_WORKFLOW.md` là luật gốc bất biến; playbook này bổ sung quy trình, guardrails và checklist chuyên biệt cho Desktop App.
> **Conditional Loading (`.ai/TASTESKILL.md`):** Chỉ đọc **Sections 0–3** khi làm backend/IPC/native bridge/logic; đọc **Sections 0–14 & Appendices** khi thiết kế hoặc sửa Desktop UI/theme/layout.

---

## Giai đoạn 1: Ý tưởng & Phân tích Nghiệp vụ (Ideation & Discovery)

- **Skills kích hoạt:** `brainstorming`, `business-requirements-analyst`.
- **Phỏng vấn Kickoff (bổ sung cho `AGENTS.md` Section 0):**
  1. **OS Target Matrix:** Hỗ trợ Windows (10/11 x64/arm64), macOS (Apple Silicon + Intel), Linux (AppImage/DEB/Flatpak)?
  2. **Offline & Storage:** App chạy offline-first hoàn toàn hay sync cloud? Có cần SQLite local hoặc mã hóa dữ liệu không?
  3. **OS Integrations:** Có cần System Tray, Autostart khi bật máy, Global Shortcuts, Deep-links (`myapp://`), hay File Associations?
  4. **Phân phối & Update:** Phát hành qua GitHub Releases + Auto-updater, Microsoft Store, hay Mac App Store (sandboxed)?
- **Chốt MVP & Khởi tạo:** Giới hạn MVP vào 1–2 OS ưu tiên nếu chưa có CI đa nền tảng; khởi tạo **`Version: 0.0.1`** trong `.ai/PROJECT_CONTEXT.md` và điền `Workflow Playbook: .ai/workflows/desktop-app.md`.

---

## Giai đoạn 2: Thiết kế Kiến trúc & Contract (Architecture & Design)

- **Skills kích hoạt:** `system-design-architect`, `writing-plans`, `.ai/TASTESKILL.md` (Sections 0–3 cho core/IPC; Sections 0–14 + Appendices cho UI).
- **Kiến trúc tách lớp (Process / Boundary Separation):**
  - Tách **UI / Renderer Layer** (không quyền OS trực tiếp) khỏi **Main / Native Core Layer** (quản lý file, DB, tray, auto-update) qua typed **IPC / Command Contract**.
  - **IPC Security (BẮT BUỘC):**
    - *Electron:* `contextIsolation: true`, `sandbox: true`, `nodeIntegration: false`, chỉ expose API tối thiểu qua `preload` + `contextBridge`, validate mọi input từ renderer bằng schema (Zod/Valibot) ở Main process.
    - *Tauri:* Giới hạn `capabilities` & `permissions` theo từng window; không mở wildcard `fs`/`shell` scope.
- **Lưu trữ & Bí mật:**
  - Dùng chuẩn OS user-data path (`appData` / `Application Support` / `XDG_DATA_HOME`) cho SQLite (bật `WAL` mode + migration có version) và config; không ghi dữ liệu vào thư mục cài đặt app.
  - Lưu token/credentials trong OS Credential Store (Windows Credential Manager/DPAPI, macOS Keychain, Linux Secret Service/`libsecret`), cấm lưu plaintext.
- **OS Integrations & Permissions:**
  - Thiết kế rõ lifecycle cho **System Tray** (minimize-to-tray vs quit), **Autostart** (opt-in qua settings, không tự bật ngầm), **Deep-links** (custom URL scheme + single-instance lock để forward URL về cửa sổ đang chạy).
  - Xin quyền file-system theo nhu cầu (file picker / Security-Scoped Bookmarks trên macOS), khai báo rõ `entitlements.plist` cho macOS Hardened Runtime / App Sandbox.
- **UX & OS Conventions:** Hỗ trợ HiDPI/fractional scaling, Dark/Light system theme, phím tắt chuẩn OS (`Cmd` trên macOS vs `Ctrl` trên Windows/Linux), và keyboard navigation đầy đủ.
- **Blueprint thư mục chuẩn:**
  ```text
  src/
    main/ | src-tauri/      # Native core, IPC handlers, DB, tray, updater
    preload/                # Typed contextBridge (nếu dùng Electron)
    renderer/ | ui/         # UI components, state, screens
    shared/                 # IPC types, validation schemas, constants
  build/ | assets/          # App icons (.ico/.icns/.png), entitlements.plist, installer scripts
  tests/                    # Unit, IPC contract, E2E desktop tests
  ```

---

## Giai đoạn 3: Khởi tạo & Môi trường Phát triển (Setup & Scaffolding)

- **Toolchain & Strict Mode:** Bật TypeScript `strict: true` / Rust `clippy` / Python `mypy` / `.NET` nullable & analyzers; cấu hình linter + formatter thống nhất.
- **`.gitignore` bổ sung cho Desktop:** Bỏ qua `dist/`, `dist-electron/`, `release/`, `out/`, `target/`, `*.dmg`, `*.exe`, `*.msi`, `*.AppImage`, `*.deb`, `*.pfx`, `*.p12`, `*.cer`, `.env*`.
- **Secrets & Signing Env:** Tạo `.env.example` liệt kê biến build/signing (`CSC_LINK`, `CSC_KEY_PASSWORD`, `APPLE_ID`, `APPLE_TEAM_ID`, `APPLE_APP_SPECIFIC_PASSWORD`, `TAURI_SIGNING_PRIVATE_KEY`) — tuyệt đối không commit certificate/key thật.
- **Đồng bộ Version & Commands:** Ghi `0.0.1` vào manifest (`package.json`, `src-tauri/tauri.conf.json`, `Cargo.toml`, `pubspec.yaml`, `.csproj`) khớp `.ai/PROJECT_CONTEXT.md`; điền đầy đủ Section 3 (`Install`, `Dev`, `Test`, `Lint`, `Typecheck`, `Build`) trong `.ai/PROJECT_CONTEXT.md`.

---

## Giai đoạn 4: Phát triển Tính năng (Iterative Development)

- **Bắt buộc TDD & YAGNI:** Tuân thủ `test-driven-development` (Red → Green → Refactor cho mọi service/IPC handler/migration) và `ponytail` (ưu tiên API native của framework, không cài dependency thừa).
- **Guardrails Desktop:**
  - Mọi tác vụ nặng (SQLite query lớn, parse file, nén/ảnh) chạy ở worker/background thread — cấm block UI thread hoặc Main event loop.
  - Chuẩn hóa đường dẫn bằng API hệ thống (`path.join`, `PathBuf`, `pathlib.Path`), không nối chuỗi `/` hoặc `\`.
  - Chặn navigation/window open tới URL lạ; sanitize link trước khi gọi `shell.openExternal` (chỉ cho phép `https://` hoặc scheme đã whitelist).
- **Error Handling & Pitfalls:**
  - Bắt `uncaughtException` / `unhandledRejection` / native panic, ghi vào rotating log file và hiện dialog khôi phục thân thiện thay vì crash im lặng.
  - Cẩn thận race condition khi đóng cửa sổ (minimize-to-tray vs quit thật) và lock file DB chưa flush trước khi app thoát.

---

## Giai đoạn 5: Kiểm thử & Verification Evidence Gate (QA & Pre-Release Verification)

- **Skills kích hoạt:** `verification-before-completion`, `systematic-debugging`.
- **Tháp kiểm thử Desktop:**
  1. **Unit & Migration Tests:** Logic nghiệp vụ, IPC schema validation, SQLite up/down migration.
  2. **IPC & Integration Tests:** Gọi command/handler thật trên temp user-data directory.
  3. **E2E Desktop UI Tests:** Playwright (Electron) / WebDriverIO (`tauri-driver`) / Flutter integration test trên luồng chính.
  4. **OS Packaging Smoke Test:** Cài đặt và chạy bản build đóng gói trên máy/VM sạch cho từng OS trong target matrix (kiểm tra icon, tray, deep-link, auto-update check, quyền đọc/ghi file).
- **Checklist trước Release (Performance, Security, A11y):**
  - **Performance:** Cold start < 2–3s; không rò rỉ memory/handle hoặc orphan child process khi mở-đóng cửa sổ lặp lại.
  - **Security:** Xác thực CSP không chứa `unsafe-inline`/`unsafe-eval` ở production; kiểm tra `preload` không lộ Node/Tauri API nguy hiểm ra `window`.
  - **Accessibility:** Đủ focus ring, `aria-label` cho icon buttons, contrast đạt chuẩn và điều hướng được bằng bàn phím.

---

## Giai đoạn 6: Đóng gói, Release & Triển khai (Packaging, SemVer & Deployment)

- **SemVer & `README.md`:** Tuân thủ `0.0.1` → `0.x.0` → `1.0.0` (dùng `-alpha`, `-beta`, `-rc`, `SNAPSHOT` trước 1.0.0). Khi bump **MAJOR** hoặc **MINOR**, **BẮT BUỘC** viết lại `README.md` theo đúng tính năng, OS hỗ trợ, hướng dẫn build/cài đặt mới nhất; cập nhật `CHANGELOG.md` và dùng **Conventional Commits**.
- **Code Signing & Notarization:**
  - **Windows:** Ký Authenticode (`signtool` / Azure Trusted Signing) để tránh cảnh báo SmartScreen.
  - **macOS:** Ký `Developer ID Application` + `Hardened Runtime` + `entitlements.plist`, sau đó submit `xcrun notarytool` và `stapler staple` lên `.dmg`/`.pkg`.
  - **Linux:** Ký `.deb`/release checksum bằng GPG.
- **Định dạng Installer & Auto-Updater:**
  - Build `NSIS (.exe)` / `MSI` / `MSIX` (Windows), `DMG` / `PKG` (macOS Universal), `AppImage` / `DEB` / `Flatpak` (Linux) qua GitHub Actions matrix.
  - Xuất bản lên **GitHub Releases** kèm file manifest update (`latest.yml` / `latest-mac.yml` / `latest.json`) đã ký chữ ký số cho `electron-updater` / `tauri-plugin-updater` / Sparkle.
  - **Rollback:** Hỗ trợ hạ cấp/ngừng cập nhật bằng cách trỏ manifest latest về bản ổn định trước đó và có flag tắt staged rollout ngay trên release server.

---

## Giai đoạn 7: Vận hành, Giám sát & Bảo trì (Post-Deploy & Operations)

- **Logging & Diagnostics:** Ghi log xoay vòng (`electron-log` / `tracing-appender`) tại thư mục logs chuẩn OS; có nút **"Export Diagnostic Bundle (.zip)"** (gồm logs, OS/arch, app version, đã mask token/PII) để user gửi kèm khi báo lỗi.
- **Crash & Error Tracking:** Tích hợp Crashpad / Sentry Desktop (opt-in theo privacy policy) kèm metadata `appVersion`, `os`, `arch`.
- **Triggers Rollback & Self-Learning:**
  - Ngừng rollout auto-update ngay nếu crash rate sau bản phát hành vượt ngưỡng, lỗi chữ ký ngăn cài đặt, hoặc hỏng migration SQLite.
  - Mọi bẫy OS/signing/packager/antivirus false-positive gặp phải khi phát hành **BẮT BUỘC** ghi lại vào `.ai/LESSONS_LEARNED.md`.

---

## Quick Gate Matrix

| Giai đoạn | Skills bắt buộc | Exit Gate (Điều kiện qua cổng) |
|---|---|---|
| **1. Ideation & Discovery** | `brainstorming`, `business-requirements-analyst` | Chốt OS matrix, offline/integration scope, `Version: 0.0.1` trong `.ai/PROJECT_CONTEXT.md` |
| **2. Architecture & Design** | `system-design-architect`, `writing-plans`, `TASTESKILL.md` | Chốt IPC security boundary, local storage/keychain, folder blueprint |
| **3. Setup & Scaffolding** | — | Strict lint/typecheck chạy sạch, sync `0.0.1` vào manifest, đủ Section 3 Commands |
| **4. Iterative Development** | `test-driven-development`, `ponytail` | Test fail→pass cho mọi logic/IPC, không block UI thread, secrets dùng OS store |
| **5. QA & Evidence Gate** | `verification-before-completion`, `systematic-debugging` | Toàn bộ unit/IPC/E2E + smoke test bản đóng gói pass có bằng chứng output mới nhất |
| **6. Packaging & Release** | `requesting-code-review`, `finishing-a-development-branch` | Đã ký/notarize installer, bump SemVer + viết lại `README.md` (nếu MAJOR/MINOR) + `CHANGELOG.md` |
| **7. Post-Deploy & Ops** | — | Có rotating logs/diagnostic export, crash alerts, cập nhật `.ai/LESSONS_LEARNED.md` |
