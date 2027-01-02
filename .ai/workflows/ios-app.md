# Playbook: iOS App (Native & Cross-Platform)

- **Phạm vi:** Ứng dụng di động mục tiêu iOS/iPadOS: **Native (Swift + SwiftUI)** hoặc **Cross-platform (Flutter / React Native target iOS)**.
- **Precedence & Core:** **`AGENTS.md`** và **`.ai/AI_WORKFLOW.md`** là bộ quy tắc lõi bắt buộc; playbook này bổ sung các pha, tiêu chuẩn kỹ thuật và checklist đặc thù cho hệ sinh thái Apple.
- **Conditional Loading:**
  - Chỉ nạp playbook này khi `.ai/PROJECT_CONTEXT.md` khai báo `Workflow Playbook: .ai/workflows/ios-app.md` (hoặc app có iOS target).
  - Với `.ai/TASTESKILL.md`: nạp **Sections 0–3** khi làm networking/Keychain/domain logic thuần; nạp **Sections 0–14 & Appendices** khi thiết kế hoặc chỉnh sửa SwiftUI / UIKit / Cupertino UI, animations, hoặc screens.

---

## Giai đoạn 1: Ý tưởng & Phân tích Nghiệp vụ (Ideation & Discovery)

- **Skills:** `brainstorming` → `business-requirements-analyst`.
- **Kickoff Questions (3–5 câu nền tảng theo `AGENTS.md` Section 0):**
  1. **Stack & Deployment Target:** Dùng Native (Swift + SwiftUI) hay Flutter/React Native? `iOS Deployment Target` tối thiểu (vd: iOS 16.0 / 17.0+) là gì?
  2. **Thiết bị hỗ trợ:** Chỉ iPhone hay Universal (iPhone + iPad), có hỗ trợ landscape hoặc Apple Watch/Widget extension?
  3. **Auth & Policy Apple:** Có đăng nhập bên thứ 3 (Google/Facebook — bắt buộc kèm **Sign in with Apple**) hay tạo tài khoản (bắt buộc có **xóa tài khoản in-app**)?
  4. **Monetization & Offline:** Có In-App Purchase (StoreKit 2), Push Notification (APNs), Camera/Location hay offline sync (SwiftData/CoreData/SQLite)?
  5. **Kênh phân phối:** App Store công khai, TestFlight Beta hay Enterprise/Unlisted?
- **MVP Scope & Init:** Chốt luồng cốt lõi trước; khởi tạo `Version: 0.0.1` trong `.ai/PROJECT_CONTEXT.md` (Section 1) và ghi rõ `Workflow Playbook: .ai/workflows/ios-app.md`.

---

## Giai đoạn 2: Thiết kế Kiến trúc & Contract (Architecture & Design)

- **Skills:** `system-design-architect`, `writing-plans`, `.ai/TASTESKILL.md` (Conditional Loading).
- **Kiến trúc & Apple HIG:**
  - Áp dụng **MVVM / TCA (The Composable Architecture) + Clean Architecture** (View → ViewModel/Reducer → UseCase/Service → Repository/API Client), không gọi API/DB trực tiếp trong View (`AGENTS.md` Section 3).
  - Tuân thủ **Apple Human Interface Guidelines (HIG)** kết hợp adaptation từ `.ai/TASTESKILL.md`: dùng **SF Symbols**, Safe Area, Dynamic Type, sheet/navigation chuẩn iOS, hạn chế design web-like lạc quẻ.
- **Bảo mật, Sandbox, Contract & Privacy Manifest:**
  - **API & Universal Links Contract:** Chốt DTO `Codable`/schema với backend và sơ đồ navigation / `associated-domains` trước khi dựng màn hình.
  - **Keychain & App Sandbox:** Lưu access token/refresh token/biometric keys trong **iOS Keychain** (tuyệt đối không lưu `UserDefaults`).
  - **ATS & Privacy:** Bật **App Transport Security (ATS)** bắt buộc HTTPS; thiết kế sớm **`PrivacyInfo.xcprivacy`** (Privacy Manifest) khai báo Required Reason APIs (`UserDefaults`, file timestamp, disk space...) và data collection.
  - **Offline & Concurrency:** Swift Concurrency (`async/await`, `@MainActor`, `Sendable`) kết hợp SwiftData/CoreData hoặc SQLite/Drift cho cross-platform.
- **Blueprint cấu trúc thư mục (Native Swift/SwiftUI tham khảo; Flutter/RN map tương đương `Features/` + `Core/`):**
  ```text
  Sources/App/
  ├── Core/          # Networking, Keychain, Storage, DesignSystem
  ├── Domain/        # Entities, Repository protocols, UseCases
  ├── Features/      # <FeatureName>/ (View, ViewModel/Reducer, Components)
  └── Resources/     # Assets.xcassets, Localizable.xcstrings, PrivacyInfo.xcprivacy
  ```

---

## Giai đoạn 3: Khởi tạo & Môi trường Phát triển (Setup & Scaffolding)

- **Toolchain & Strict Mode:**
  - **Native:** Xcode (mới nhất hỗ trợ SDK yêu cầu), Swift Strict Concurrency (`SWIFT_STRICT_CONCURRENCY = complete`), `SwiftLint` / `SwiftFormat`, Swift Package Manager (SPM) hoặc CocoaPods.
  - **Cross-platform:** Flutter (`flutter doctor`, `dart analyze`) hoặc React Native (`eslint`, `tsc --noEmit`, `pod install`).
- **`.gitignore` & Secrets:** Chặn tuyệt đối `*.p12`, `*.cer`, `*.mobileprovision`, `AuthKey_*.p8`, `GoogleService-Info.plist` (nếu chứa env riêng), `DerivedData/`, `Pods/` (tùy policy), `.env`. Dùng `.xcconfig` tách `Debug/Staging/Release` và tạo `.env.example`.
- **Đồng bộ Version (`0.0.1`):**
  - Đồng bộ `Version: 0.0.1` trong `.ai/PROJECT_CONTEXT.md` với `MARKETING_VERSION` / `CFBundleShortVersionString = "0.0.1"` và `CURRENT_PROJECT_VERSION` / `CFBundleVersion = "1"` trong Xcode/`Info.plist` (hoặc `version: 0.0.1+1` trong `pubspec.yaml`, `"version": "0.0.1"` trong `package.json`).
- **Cập nhật `.ai/PROJECT_CONTEXT.md` Section 3 (Commands):**
  - Ghi rõ các lệnh thật: `Install` (`swift package resolve` / `pod install` / `flutter pub get`), `Dev` (run simulator), `Test` (`xcodebuild test -scheme ... -destination ...`), `Lint` (`swiftlint`), `Typecheck` (`xcodebuild build-for-testing ...`), `Build` (`xcodebuild archive`).

---

## Giai đoạn 4: Phát triển Tính năng (Iterative Development)

- **Skills bắt buộc:** `test-driven-development` (viết `XCTest` / Swift Testing `@Test` cho ViewModel, Reducer, Repository fail trước → code tối thiểu → refactor), `ponytail` (YAGNI, ưu tiên Swift stdlib, `URLSession`, Apple frameworks trước khi kéo dependency ngoài).
- **Guardrails đặc thù iOS:**
  - **Concurrency & Memory:** Update UI trên `@MainActor`; tránh retain cycle (`[weak self]` trong closures/Combine); cancel `Task` khi View biến mất (`.task { ... }`).
  - **Error Handling & UX:** Map `URLError` / decoding / Keychain status sang domain error có thông điệp rõ ràng; chặn double-tap khi submit; hỗ trợ localization (`String(localized:)` / `Localizable.xcstrings`).
- **Cạm bẫy hay gặp:** Thiếu `NS*UsageDescription` trong `Info.plist` (gây crash ngay khi gọi Camera/Location/Photos), quên `PrivacyInfo.xcprivacy` của SDK bên thứ 3, hoặc dùng private API bị Apple reject.

---

## Giai đoạn 5: Kiểm thử & Verification Evidence Gate (QA & Pre-Release)

- **Skills:** `verification-before-completion` (luôn chạy lệnh kiểm thử sau lần sửa cuối và đọc exit code/output thật), `systematic-debugging`.
- **Ma trận kiểm thử:**
  - **Unit & UI Tests:** `XCTest` / Swift Testing (`@Test`) cho business logic; `XCUITest` (hoặc Flutter/Maestro) cho luồng onboarding, auth, Keychain session, deep link / Universal Links.
  - **Simulator & Real Device Matrix:** Kiểm thử trên nhiều kích thước (iPhone SE nhỏ → Pro Max → iPad nếu hỗ trợ), nhiều phiên bản iOS trong phạm vi support, và **thiết bị thật** cho APNs, Biometrics (Face ID/Touch ID), Camera, IAP Sandbox.
- **Checklists Performance, Security & Accessibility:**
  - **Performance:** Profile memory leaks, retain cycles và main-thread hangs bằng **Xcode Instruments** (Leaks, Time Profiler); kiểm tra app launch time và kích thước `.ipa`.
  - **Security & Privacy:** Rà soát không lưu secrets ở `UserDefaults`/logs, kiểm tra ATS & `PrivacyInfo.xcprivacy` hợp lệ (kể cả của các SDK bên thứ 3).
  - **Accessibility (A11y):** Kiểm tra **VoiceOver** labels/traits, **Dynamic Type** (cỡ chữ Accessibility không vỡ/che layout), touch target tối thiểu `44pt` và Dark Mode contrast.

---

## Giai đoạn 6: Đóng gói, Release & Triển khai (Packaging, SemVer & Deployment)

- **SemVer & `README.md` Sync:**
  - Nâng version theo SemVer (`0.0.1` → `0.x.0` cho tính năng mới → `1.0.0`; dùng `-alpha`, `-beta`, `-rc`, hoặc `SNAPSHOT` cho giai đoạn tiền phát hành/nội bộ), đồng bộ `CFBundleShortVersionString` và tăng `CFBundleVersion` (build number duy nhất cho mỗi bản upload).
  - **BẮT BUỘC** viết lại toàn bộ `README.md` mỗi khi nâng **MAJOR** hoặc **MINOR**; cập nhật `CHANGELOG.md` và commit theo **Conventional Commits**.
- **Signing & App Store Review Checklist:**
  - Quản lý Apple Developer Certificates & Provisioning Profiles bằng **`fastlane match`** (lưu encrypted repo riêng) hoặc Xcode Cloud + **App Store Connect API Key (`.p8`)** trong CI Secrets.
  - Rà soát trước khi submit: App Privacy nutrition labels khớp code & `PrivacyInfo.xcprivacy`, tài khoản demo cho Apple Reviewer, **Sign in with Apple** (nếu có OAuth khác), tính năng **Delete Account** hoạt động thật.
- **CI/CD & Phát hành:**
  - Pipeline **Xcode Cloud / GitHub Actions (macOS runner) + Fastlane (`gym`, `pilot`, `deliver`)**: Test → Archive `.ipa` → Upload **TestFlight (Internal → External Beta)** → Submit **App Store Review** với **Phased Release (7 ngày)**.
  - **Rollback Plan:** Không thể downgrade trực tiếp trên App Store; nếu có sự cố khi đang rollout, **Pause Phased Release** ngay trên App Store Connect và đẩy bản hotfix (`PATCH` + tăng `CFBundleVersion`) kèm **Expedited App Review** nếu khẩn cấp.

---

## Giai đoạn 7: Vận hành, Giám sát & Bảo trì (Post-Deploy & Operations)

- **Structured Logging:** Dùng `OSLog`/`Logger` phân tách `subsystem`/`category` và đánh dấu `privacy: .private` cho dữ liệu nhạy cảm; tuyệt đối không `print()` token/PII ra console ở bản `Release`.
- **Crash & Telemetry Monitoring:** Theo dõi **Xcode Organizer / MetricKit** (crash reports, hang rate, disk writes, launch time, battery) và **Firebase Crashlytics** (tự động upload **dSYM** trên CI để symbolicate stacktrace).
- **Ngưỡng cảnh báo & Rollback Trigger:** Đặt alert khi crash-free rate tụt ngưỡng (vd: `< 99.5%`) hoặc hang rate tăng đột biến sau bản release mới → tạm dừng Phased Release ngay.
- **Feedback Loop vào `.ai/LESSONS_LEARNED.md`:** Mọi lý do App Store Review rejection (Guideline 2.1, 4.x, 5.1.1...), lỗi provisioning/signing, hoặc breaking change của Xcode/iOS SDK mới phải được ghi lại vào `.ai/LESSONS_LEARNED.md`.

---

## Quick Gate Matrix

| Giai đoạn | Routed Skills | Exit Gate (Điều kiện qua cổng) |
|---|---|---|
| **1. Ideation & Discovery** | `brainstorming`, `business-requirements-analyst` | Chốt 3–5 câu kickoff, scope MVP, init `0.0.1` & `Workflow Playbook` trong `.ai/PROJECT_CONTEXT.md` |
| **2. Architecture & Design** | `system-design-architect`, `writing-plans`, `.ai/TASTESKILL.md` | Chốt MVVM/TCA + Clean Arch, Keychain/ATS/`PrivacyInfo.xcprivacy` & cấu trúc thư mục |
| **3. Setup & Scaffolding** | *(Core rules)* | Strict concurrency & SwiftLint sạch, `.gitignore` chặn `.p12`/`.p8`, sync `0.0.1`, điền Section 3 Commands |
| **4. Iterative Development** | `test-driven-development`, `ponytail` | Test fail→pass cho logic/ViewModel, `@MainActor`-safe, không retain cycle/force-unwrap ẩu |
| **5. QA & Verification Gate** | `verification-before-completion`, `systematic-debugging` | `XCTest`/`XCUITest` pass với output thật trên simulator + device thật (A11y/Dynamic Type/VoiceOver) |
| **6. Packaging & Deployment** | `requesting-code-review`, `finishing-a-development-branch` | Tăng `CFBundleVersion` + SemVer, rewrite `README.md` (nếu MAJOR/MINOR), TestFlight → App Store |
| **7. Post-Deploy & Ops** | *(Core memory update)* | Upload dSYM, giám sát MetricKit/Crashlytics, ghi review notes/lỗi mới vào `.ai/LESSONS_LEARNED.md` |
