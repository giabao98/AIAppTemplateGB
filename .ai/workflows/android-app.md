# Playbook: Android App (Native & Cross-Platform)

- **Phạm vi:** Ứng dụng di động mục tiêu Android: **Native (Kotlin + Jetpack Compose)** hoặc **Cross-platform (Flutter / React Native target Android)**.
- **Precedence & Core:** **`AGENTS.md`** và **`.ai/AI_WORKFLOW.md`** là bộ quy tắc lõi bắt buộc; playbook này bổ sung các pha, tiêu chuẩn kỹ thuật và checklist đặc thù cho Android.
- **Conditional Loading:**
  - Chỉ nạp playbook này khi `.ai/PROJECT_CONTEXT.md` khai báo `Workflow Playbook: .ai/workflows/android-app.md` (hoặc app có Android target).
  - Với `.ai/TASTESKILL.md`: nạp **Sections 0–3** khi làm data/repository/background service thuần; nạp **Sections 0–14 & Appendices** khi thiết kế hoặc chỉnh sửa Jetpack Compose / Material 3 UI, animations, hoặc screens.

---

## Giai đoạn 1: Ý tưởng & Phân tích Nghiệp vụ (Ideation & Discovery)

- **Skills:** `brainstorming` → `business-requirements-analyst`.
- **Kickoff Questions (3–5 câu nền tảng theo `AGENTS.md` Section 0):**
  1. **Stack & Min/Target SDK:** Dùng Native (Kotlin + Compose) hay Flutter/React Native? `minSdk` (vd: API 26+) và `targetSdk` (mới nhất của Play Store) là bao nhiêu?
  2. **Nhóm thiết bị & Form factor:** Chỉ phone hay hỗ trợ thêm tablet/foldable, màn hình ngang?
  3. **Offline & Quyền hệ thống:** App có cần chạy offline-first, background sync (`WorkManager`), camera, GPS, Bluetooth hay Push Notification (FCM) không?
  4. **User Roles & Auth:** Có phân quyền role, đăng nhập OAuth/Biometric hay anonymous/guest mode?
  5. **Phân phối:** Phát hành qua Google Play Console, internal MDM hay sideload APK?
- **MVP Scope & Init:** Chốt core user flows trước khi dựng màn hình phụ; khởi tạo `Version: 0.0.1` trong `.ai/PROJECT_CONTEXT.md` (Section 1) và ghi rõ `Workflow Playbook: .ai/workflows/android-app.md`.

---

## Giai đoạn 2: Thiết kế Kiến trúc & Contract (Architecture & Design)

- **Skills:** `system-design-architect`, `writing-plans`, `.ai/TASTESKILL.md` (Conditional Loading).
- **Kiến trúc & UI System:**
  - Áp dụng **MVVM / MVI + Clean Architecture** (UI Layer → StateHolder/ViewModel → Domain UseCases → Data Repository/Sources), tách biệt hoàn toàn UI khỏi DB/API (`AGENTS.md` Section 3).
  - Tuân thủ **Material 3** (Dynamic Color, `WindowSizeClass`, edge-to-edge, Compose Material Icons) kết hợp adaptation từ `.ai/TASTESKILL.md` (tránh UI gradient tím sến mặc định).
- **Data, Offline, Contract & Bảo mật Android:**
  - **API & Deep Link Contract:** Chốt DTO/schema với backend (OpenAPI/JSON) và sơ đồ navigation/deep link (`App Links`) trước khi code UI.
  - **Offline-first:** Local DB với **Room / SQLite** (hoặc Drift/WatermelonDB cho Flutter/RN), định rõ chiến lược sync, cache TTL và conflict resolution.
  - **Permissions & Storage:** Thiết kế luồng xin **Runtime Permissions** đúng ngữ cảnh (Android 13+ `POST_NOTIFICATIONS`, granular media); dùng **Scoped Storage** (`MediaStore` / Storage Access Framework), không xin quyền storage rộng trái chính sách Play.
  - **Background & Secrets:** Dùng `WorkManager` cho tác vụ nền có điều kiện mạng/pin; lưu token nhạy cảm trong `EncryptedSharedPreferences` / Android Keystore.
- **Blueprint cấu trúc thư mục (Native Kotlin/Compose tham khảo; Flutter/RN map tương đương `features/` + `core/`):**
  ```text
  app/src/main/java/<pkg>/
  ├── data/          # remote (Retrofit/Ktor), local (Room DAO), repository impl
  ├── domain/        # models, repository interfaces, usecases
  ├── ui/            # theme (Material3), components, navigation, screens/<feature>/
  └── di/            # Hilt / Koin modules
  ```

---

## Giai đoạn 3: Khởi tạo & Môi trường Phát triển (Setup & Scaffolding)

- **Toolchain & Strict Mode:**
  - **Native:** JDK (17+), Android SDK & Gradle Wrapper (`./gradlew`); bật `ktlint` / `detekt` / `Android Lint` và treat warnings as errors khi phù hợp.
  - **Cross-platform:** Flutter (`flutter doctor`, `dart analyze`, `flutter_lints`) hoặc React Native (`eslint`, `tsc --noEmit`, Hermes/New Architecture).
- **`.gitignore` & Secrets:** Chặn tuyệt đối `*.jks`, `*.keystore`, `keystore.properties`, `local.properties`, `google-services.json` (nếu chứa key nhạy cảm/env riêng), `.env`, `build/`, `.gradle/`. Tạo `.env.example` và `keystore.properties.example` cho team.
- **Đồng bộ Version (`0.0.1`):**
  - Đồng bộ `Version: 0.0.1` trong `.ai/PROJECT_CONTEXT.md` với manifest stack: `versionName = "0.0.1"` + `versionCode = 1` trong `app/build.gradle.kts` (hoặc `version: 0.0.1+1` trong `pubspec.yaml`, `"version": "0.0.1"` + `versionCode 1` trong `package.json`/`android/app/build.gradle`).
- **Cập nhật `.ai/PROJECT_CONTEXT.md` Section 3 (Commands):**
  - Ghi rõ các lệnh thật: `Install` (`./gradlew --refresh-dependencies` / `flutter pub get` / `npm ci`), `Dev` (run debug trên emulator/device), `Test` (`./gradlew testDebugUnitTest` / `flutter test`), `Lint` (`./gradlew lintDebug ktlintCheck`), `Typecheck` (compile Kotlin/TS/Dart), `Build` (`./gradlew bundleRelease`).

---

## Giai đoạn 4: Phát triển Tính năng (Iterative Development)

- **Skills bắt buộc:** `test-driven-development` (viết unit test cho ViewModel/UseCase/Repository fail trước → implement tối thiểu → refactor), `ponytail` (YAGNI, tận dụng Jetpack/stdlib thay vì thêm SDK nặng không cần thiết).
- **Guardrails đặc thù Android:**
  - **Lifecycle & State:** Collect `StateFlow` an toàn theo lifecycle (`collectAsStateWithLifecycle`); không giữ reference `Context`/`Activity` trong `ViewModel` để tránh memory leak.
  - **Main Thread Safety:** Mọi I/O (Room, network, file) phải chạy trên `Dispatchers.IO` / isolate / async thread; giữ frame time < 16ms tránh jank và ANR.
  - **Error Handling & Retry:** Map network/DB exceptions sang typed domain errors (`Result` / `UiState.Error`), có retry có kiểm soát và double-tap guard cho nút submit.
- **Cạm bẫy hay gặp:** Quên `ProGuard/R8` keep rules cho DTO (gây crash bản release), hardcode URL/API key trong `BuildConfig` công khai, hoặc quên xử lý process death (`SavedStateHandle`).

---

## Giai đoạn 5: Kiểm thử & Verification Evidence Gate (QA & Pre-Release)

- **Skills:** `verification-before-completion` (chỉ kết luận pass sau khi chạy lệnh và đọc output thật sau lần sửa cuối), `systematic-debugging`.
- **Ma trận kiểm thử:**
  - **Unit & Integration:** ViewModel state transitions, Repository mapping, Room migration tests (in-memory DB).
  - **UI / E2E:** Compose UI test (`createComposeRule`) / Espresso / Flutter integration test / Maestro cho luồng auth, offline fallback, permission denied/permanently denied.
  - **Device & OS Matrix:** Test trên nhiều API levels (minSdk → targetSdk), kích thước màn hình (compact → tablet/foldable), xoay màn hình và low-memory process death.
- **Checklists Performance, Security & Accessibility:**
  - **Performance:** Kiểm tra cold start, frame drops (Layout Inspector / Macrobenchmark / Baseline Profiles), kích thước AAB/APK và memory leaks.
  - **Security & R8:** Bật `isMinifyEnabled = true` + `isShrinkResources = true` trên bản `release`/`staging` và smoke-test lại toàn bộ luồng; không expose `exported=true` cho Activity/Receiver ngoài ý muốn, tắt `allowBackup` hoặc cấu hình backup rules rõ ràng.
  - **Accessibility (A11y):** Đủ `contentDescription` cho TalkBack, touch target tối thiểu `48dp`, kiểm tra Dark Mode và font scaling `1.3x–2.0x` không cắt chữ.

---

## Giai đoạn 6: Đóng gói, Release & Triển khai (Packaging, SemVer & Deployment)

- **SemVer & `README.md` Sync:**
  - Nâng version theo SemVer (`0.0.1` → `0.x.0` cho tính năng mới → `1.0.0` cho stable; dùng `-alpha`, `-beta`, `-rc`, hoặc `SNAPSHOT` khi build thử nghiệm/nội bộ), luôn tăng `versionCode` (Android Play Store yêu cầu số nguyên tăng nghiêm ngặt) đồng bộ cùng `versionName`.
  - **BẮT BUỘC** viết lại toàn bộ `README.md` mỗi khi nâng **MAJOR** hoặc **MINOR**; cập nhật `CHANGELOG.md` và commit theo **Conventional Commits**.
- **Signing & Build AAB:**
  - Lưu **Upload Keystore** (`.jks`) + mật khẩu trong CI/CD Secrets (GitHub Actions Secrets / Vault), bật **Google Play App Signing**.
  - Build Android App Bundle chuẩn Play Store: `./gradlew bundleRelease` (hoặc `flutter build appbundle --release`), kiểm tra bằng `bundletool` nếu cần.
- **CI/CD & Phát hành theo Track:**
  - Tự động hóa qua **GitHub Actions + Fastlane (`supply`)**: chạy Lint + Unit Test → Build signed `.aab` → Upload lên Google Play Console theo thứ tự **Internal Testing → Closed Testing → Production (Staged Rollout 10% → 50% → 100%)**.
  - **Rollback Plan:** Giữ nguyên artifact/track trước đó; nếu phát hiện crash hoặc ANR bất thường khi staged rollout, **Halt rollout** ngay trên Play Console và phát hành bản hotfix tăng `versionCode` + `PATCH` version.

---

## Giai đoạn 7: Vận hành, Giám sát & Bảo trì (Post-Deploy & Operations)

- **Structured Logging:** Tắt debug logs (`Timber`/Logcat) trên bản `release`, không log PII, access token hay payload nhạy cảm vào hệ thống log/crash breadcrumbs.
- **Crash & Performance Monitoring:** Theo dõi **Firebase Crashlytics** (upload `mapping.txt` của R8 tự động trên CI để giải mã stacktrace) và **Google Play Vitals** (Crash rate, **ANR rate**, slow rendering, cold start time, battery wakeups).
- **Ngưỡng cảnh báo & Rollback Trigger:** Đặt alert khi crash-free users giảm dưới ngưỡng (vd: `< 99.5%`) hoặc ANR vượt bad behavior threshold của Play Console → dừng staged rollout ngay lập tức.
- **Feedback Loop vào `.ai/LESSONS_LEARNED.md`:** Mọi lỗi đặc thù thiết bị/OEM (Xiaomi/Samsung background kill), lỗi R8, hoặc policy rejection từ Google Play Review đều phải ghi lại vào `.ai/LESSONS_LEARNED.md` để AI tránh lặp lại ở các sprint sau.

---

## Quick Gate Matrix

| Giai đoạn | Routed Skills | Exit Gate (Điều kiện qua cổng) |
|---|---|---|
| **1. Ideation & Discovery** | `brainstorming`, `business-requirements-analyst` | Chốt 3–5 câu kickoff, scope MVP, init `0.0.1` & `Workflow Playbook` trong `.ai/PROJECT_CONTEXT.md` |
| **2. Architecture & Design** | `system-design-architect`, `writing-plans`, `.ai/TASTESKILL.md` | Chốt MVVM/MVI + Clean Arch, offline/Room strategy, permissions & cấu trúc thư mục |
| **3. Setup & Scaffolding** | *(Core rules)* | Lint/strict chạy sạch, `.gitignore` chặn keystore/secrets, sync `0.0.1`, điền Section 3 Commands |
| **4. Iterative Development** | `test-driven-development`, `ponytail` | Test fail→pass cho logic/ViewModel, lifecycle-safe state, không leak/I/O trên main thread |
| **5. QA & Verification Gate** | `verification-before-completion`, `systematic-debugging` | Unit + UI/E2E + release R8 smoke test pass với bằng chứng output thật trên device/API matrix |
| **6. Packaging & Deployment** | `requesting-code-review`, `finishing-a-development-branch` | Tăng `versionCode` + SemVer, rewrite `README.md` (nếu MAJOR/MINOR), ký AAB & đẩy Play track |
| **7. Post-Deploy & Ops** | *(Core memory update)* | Upload R8 mapping, giám sát Crashlytics/Play Vitals, ghi bài học mới vào `.ai/LESSONS_LEARNED.md` |
