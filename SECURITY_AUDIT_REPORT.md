# BY3LY Flutter Mobile Application — Security Audit Report

**Audit date:** 2026-11-30
**Target:** BY3LY Flutter app (`lib/`, `android/`, `ios/`, `pubspec.yaml`, `pubspec.lock`)
**Auditor:** Static source review + local tool verification (no production/destructive testing performed)
**Frameworks referenced:** OWASP MASVS / MASTG (mobile), OWASP ASVS (API/auth concepts)

> **Important:** No application code was modified during this audit. No API keys, tokens, or credentials are reproduced in this document — only their file locations are referenced. Findings that can only be confirmed with the backend are explicitly separated into a "Potential risks / backend verification" section.

---

## 1. Executive summary

The application implements several good security foundations: the bearer token is stored in `FlutterSecureStorage` (with a migration away from legacy plaintext storage), HTTPS is used for all live API traffic, Android R8 minification is enabled, iOS ATS is not weakened, most logging is wrapped in `kDebugMode` checks, there is no in-app WebView, and `flutter analyze` reports **no issues**.

However, the audit identified a number of weaknesses. The most significant is that the **Android release build is explicitly signed with the debug signing configuration**, which undermines application integrity. In addition, **raw `debugPrint` calls remain in ~40 locations and Flutter's `debugPrint` logs even in release builds**, contrary to the project's own release report. There is **no certificate pinning**, **no root/jailbreak or tamper detection**, **logout is not fail-safe**, and the **change-password flow substitutes the access token for the old password**. Several client-side validations (OTP length, positive top-up amount) are weak and must be backed by server enforcement.

**No Critical-severity issue was confirmed from client source alone.** One High-severity issue, eight Medium issues, and several Low/informational items are documented below.

### Severity summary

| Severity | Count | IDs |
|---|---|---|
| Critical | 0 | — |
| High | 1 | F-01 |
| Medium | 8 | F-02 … F-09 |
| Low | 9 | F-10 … F-18 |
| Informational / positive | 5 | O-01 … O-05 |
| Requires backend verification | 6 | B-01 … B-06 |

---

## 2. Scope, methodology and tooling

### Areas reviewed
- Authentication & session management (login, register, OTP, logout, delete account, change password)
- Local storage (`FlutterSecureStorage`, `SharedPreferences`, token migration)
- API communication (Dio interceptor, endpoints, TLS, error handling, logging)
- Application integrity & reverse engineering (Android Gradle/manifest, iOS project/plist, signing, obfuscation)
- Input validation, URL handling, WebView/HTML rendering, notifications, clipboard
- Android platform configuration (manifest, permissions, backup, network security config)
- iOS platform configuration (Info.plist, ATS, entitlements, signing)
- Third-party packages and SDKs (Firebase, Shorebird, dependency versions)
- Payment & business logic (subscriptions, wallet top-up, transfer receipts)

### Tools executed locally

| Tool / command | Result |
|---|---|
| `flutter analyze --no-fatal-infos --no-fatal-warnings` | **No issues found** (ran in 11.7s), Flutter 3.47.1 / Dart 3.13.1 |
| `dart pub outdated` | 37 dependencies locked to older versions; 27 constrained to older resolvable versions (details in F-17) |
| `dart pub audit` | **Not supported** by this Dart SDK (`Could not find a subcommand named "audit"`). Advisory/OSV lookup was not available offline. |
| Manual review of `AndroidManifest.xml`, `build.gradle.kts`, `Info.plist`, `project.pbxproj`, xcconfigs | Findings F-01, F-06, F-16 |
| Repo scan for secrets / keystores / deep links / WebView / clipboard | No private keys, no committed keystore, no WebView, no custom URL scheme found |

### Limitations
- **Backend source/code is not in scope/repository.** All statements about token expiration, revocation, OTP generation, rate limiting, payment confirmation, idempotency and authorization are marked as "requires backend verification".
- No built **APK/IPA** was present in the workspace, so MobSF / apktool / class-dump dynamic inspection was not performed. Findings are from source and build configuration.
- No destructive tests, no tests against production, no interception of live traffic.

---

## 3. Confirmed vulnerabilities

### F-01 — Android release build signed with the debug keystore
**Severity: High** · **Category: Application integrity / reverse engineering**

**Location**
- `android/app/build.gradle.kts:38-49` — `buildTypes.release.signingConfig = signingConfigs.getByName("debug")` (explicit TODO comment acknowledges it).

**Technical explanation**
The release variant is deliberately signed with Flutter's debug signing config. The Android debug keystore uses the well-known alias `androiddebugkey` and password `android`, and is generated locally by the Android SDK/Flutter tooling. Anyone can reproduce this signing identity. A production APK signed with it provides no authenticity guarantee and can be replaced by a maliciously modified APK that carries the same signature (where the update path permits it). It also prevents proper key rotation and invalidates integrity signals such as Play App Signing/Play Integrity assumptions if the app is sideloaded.

**Impact**
- Attacker can distribute a modified "BY3LY" APK that appears to come from the same publisher.
- Loss of non-repudiation and update-security; users cannot distinguish genuine from tampered builds.

**Proof of concept (safe, static)**
Inspect `android/app/build.gradle.kts` lines 46-48; the TODO and `signingConfig = signingConfigs.getByName("debug")` are unambiguous. No build/installation is required to confirm.

**Remediation**
1. Generate a dedicated release/upload keystore; store it outside the repository (CI secret / secure keystore service).
2. Add a `signingConfigs.release` block reading keystore path, store password, key alias and key password from environment variables or `keystore.properties` (git-ignored).
3. Point `buildTypes.release.signingConfig` to the new config; enable Play App Signing for Play distribution.
4. If a version signed with the debug key has already been distributed, coordinate a key upgrade with the store.

---

### F-02 — Raw `debugPrint` calls remain and write to logs in release builds
**Severity: Medium** · **Category: Data leakage / logging**

**Location (representative; 40+ unguarded calls found)**
- `lib/features/chat/presentation/views/chat_widgets/chat_message_bubble.dart:198-209` — logs the full raw and resolved image URL from chat messages.
- `lib/features/login/presentation/view_model/login_cubit.dart:61` — logs secure-storage exception detail.
- `lib/core/notifications/app_notifications.dart:30,41,60,72,113,126,136` and `lib/core/notifications/notification_service.dart:103` — FCM message IDs and error details.
- `lib/features/advertisements/data/repos/advertisements_repos_imple.dart`, `statistics_repos_imple.dart`, `privacy_repo_imple.dart`, `legal_content_repos_imple.dart`, `product_details_repo_imple.dart`, `chat_repository_impl.dart`, `support_chat_repository_impl.dart`, `help_support_cubit.dart:27,32`, etc. — error strings, stack traces, URIs.

**Technical explanation**
Flutter's own documentation states: *"The `debugPrint` function logs to console even in release mode. As per convention, calls to `debugPrint` should be within a debug mode check or an assert."* The project converted many prints into gated `logError/logSuccess/logWarning` helpers (`lib/core/extensions/log.dart`), but a large number of direct `debugPrint` calls remain. `BY3LY_FINAL_RELEASE_REPORT.md` claims "zero prints in Release" — this is inaccurate.

The most sensitive residual case is chat image URLs: they come from server/P2P message content and may contain signed URLs or tokens in query strings; these are emitted to `logcat` / the iOS console in production. `DioException.toString()` in the pinned Dio version does not include headers/body by default, so bearer tokens are not leaked by these particular error logs — but URLs, identifiers and backend error detail still are.

**Impact**
- Sensitive URLs / identifiers readable from device logs via ADB, third-party log readers on older Android, or device management tooling.
- Information disclosure that aids reconnaissance; potential exposure of signed asset URLs.

**Proof of concept (safe, static)**
Flutter SDK source `packages/flutter/lib/src/foundation/print.dart` documents release logging; compare with the raw call sites above. No device needed.

**Remediation**
1. Replace every direct `debugPrint` with the existing `logError/logWarning/logSuccess` helpers or wrap in `if (kDebugMode)`.
2. Never log full URLs, message payloads, exception objects or stack traces in release; log endpoint name + status code only.
3. Add a CI/lint check (custom analysis rule or grep gate) forbidding `debugPrint(` outside `core/extensions/log.dart`.
4. Correct the claim in `BY3LY_FINAL_RELEASE_REPORT.md` after remediation.

---

### F-03 — Bearer token, passwords, OTP and PII printed in debug builds
**Severity: Medium** · **Category: Sensitive data exposure in logs**

**Location**
- `lib/core/app_services/remote_services/api_service.dart:50-53` — logs `options.headers` (includes `Authorization: Bearer …`), `options.data` (login password, OTP) and query parameters. `:61` logs the entire response body (tokens, user PII).
- `lib/core/utils/bloc_observer.dart:9-29` — logs every event/state; states include `LoginModel` and `OtpModel` carrying `user.token`.
- `lib/core/utils/app_initializer.dart:48-49` — `logSuccess("Retrieved token: $token")`.
- `lib/core/utils/get_device_token.dart:47,67,83` — logs full FCM/APNS tokens.
- `lib/core/app_services/remote_services/api_service.dart:82-92` — `PrettyDioLogger` with request headers/body enabled in debug.

**Technical explanation**
These calls are gated by `kDebugMode`, so they do not affect production builds. Nevertheless, debug/profile builds distributed to testers or QA can be inspected. Logging a session token and password in clear text in logs is never necessary.

**Impact**
- Credential recovery from any distributed debug build or developer machine; session hijacking if logs are collected by a third-party diagnostic tool.
- FCM token disclosure enables targeted push messages if combined with Firebase server credentials.

**Remediation**
- Remove token/password/OTP values from all log statements; log only metadata (method, endpoint, status code, masked token such as `abcd…wxyz`).
- Configure `PrettyDioLogger` to exclude headers and bodies, or remove it entirely.
- Do not log whole BLoC states containing auth models; override `toString()` to redact secrets.

---

### F-04 — No certificate pinning / no Android network security configuration
**Severity: Medium** · **Category: API communication security**

**Location**
- `lib/core/app_services/remote_services/api_service.dart:19-95` — Dio is created with default `HttpClientAdapter`; no pinning or custom TLS validation is configured.
- `android/app/src/main/res/` — no `xml/network_security_config.xml` exists (directory absent).
- `lib/core/app_services/remote_services/end_points.dart:4` — live `baseUrl` is HTTPS; a legacy HTTP URL remains commented at line 3.

**Technical explanation**
HTTPS is used and certificate validation is **not** disabled (good), but the app trusts any CA trusted by the OS. On a device with a user-installed CA (common with corporate proxies, “https inspection”, or malware), an attacker can terminate TLS and read/modify bearer tokens, password/OTP submissions and payment data. Android's default `cleartextTrafficPermitted` is false for `targetSdk >= 28`, so cleartext is effectively disabled for the live endpoint, but this is implicit rather than enforced by an explicit config.

**Impact**
- Man-in-the-middle interception of session tokens and sensitive requests on hostile or misconfigured networks.
- No protection against malicious CA installation on compromised devices.

**Remediation**
1. Add `android/app/src/main/res/xml/network_security_config.xml` with `cleartextTrafficPermitted="false"` and a `pin-set` (primary + backup pin) for `by3li.axeviadigital.com`; reference it via `android:networkSecurityConfig` in `AndroidManifest.xml`.
2. For iOS, add a pinned trust evaluation in the Dio `HttpClient` adapter via `securityContext`/`BadCertificateCallback` that *verifies* the chain against bundled public-key hashes (never return `true` unconditionally).
3. Implement pin rotation (at least two pins, remote-configurable backup) and test expiry handling.
4. Remove stale commented HTTP endpoint to prevent accidental reactivation.

---

### F-05 — Android backup not disabled; SharedPreferences can be extracted
**Severity: Medium** · **Category: Secure local storage / Android**

**Location**
- `android/app/src/main/AndroidManifest.xml:7-10` — `<application>` has no `android:allowBackup="false"`, no `android:dataExtractionRules`, no `android:fullBackupContent`.

**Technical explanation**
`android:allowBackup` defaults to `true`. On Android 12+ `dataExtractionRules` governs cloud/device-to-device transfer; on older versions `allowBackup` governs ADB backup. The app's `SharedPreferences` (`CacheHelper`) stores `fcmToken`, `fcmTokenSynced`, `email`, `isGuest`, `isActive`, `requiresOtp`, `language`, `firstRun` in plaintext XML. The live bearer token is correctly in `FlutterSecureStorage` (Android Keystore-backed), so it is not in this backup — but the FCM token and PII are.

**Impact**
- A backup restored to another device (or ADB backup on older devices) exposes the user's email and FCM registration token.
- Combined with F-15 and a leaked Firebase server key, this enables targeted notification phishing.

**Remediation**
1. Set `android:allowBackup="false"` and `android:dataExtractionRules` / `fullBackupContent` excluding app data.
2. Move `fcmToken`, `email` and other account data into `FlutterSecureStorage` (see F-15).
3. Verify by taking a local backup of a release build and confirming no app data is included.

---

### F-06 — No root/jailbreak, debugger or runtime-tampering detection
**Severity: Medium (defense-in-depth / potential risk)** · **Category: Application integrity**

**Location**
- No implementation found anywhere in `lib/`, `android/` or `ios/` (searches for root/jailbreak/Frida/tamper/integrity returned no results).

**Technical explanation**
For an app handling payments, account credentials and PII, MASVS-RESILIENCE controls are expected. Without jailbreak/root detection, Play Integrity/App Attest, or anti-hooking checks, a compromised device can:
- extract keys from `FlutterSecureStorage` / Keychain,
- dump the in-memory token (`CacheTokenManger.userToken`),
- hook auth/validation methods with Frida,
- install a malicious CA to defeat TLS (compounding F-04).

**Impact**
- Increased feasibility of account takeover and payment manipulation on compromised devices. These are client-side hardening controls only and must not replace backend authorization.

**Remediation**
- Add root/jailbreak detection as a *warning/telemetry* signal and, for high-risk flows, block or step-up authentication.
- Integrate Play Integrity (Android) and DeviceCheck/App Attest (iOS) with backend-verified tokens.
- Detect debugger/Frida where practical; use screen-mask on app switcher for sensitive screens.
- Keep all authorization decisions on the server.

---

### F-07 — Logout is not fail-safe and session cleanup is incomplete
**Severity: Medium** · **Category: Authentication & session management**

**Location**
- `lib/features/profile/presentation/view_model/profile_cubit.dart:79-93` and `:112-119`
- `lib/features/profile/presentation/views/profile_widgets/logout_dialog.dart:13-32`
- `lib/core/shared_cubits/auth_cubit/auth_cubit.dart:44-50`

**Technical explanation**
`ProfileCubit.logout()` only clears local session data **after** the server logout returns success. On `LogoutErrorState` (offline, timeout, 5xx) the token remains in secure storage and in memory, and the UI only shows a toast — the user cannot log out. `_clearSession()` removes `userToken`, `isGuest` and `email`, but leaves `fcmToken`, `fcmTokenSynced`, `requiresOtp`, `isActive` and any other secure-storage entries. `AuthCubit.logout()` (used by guest exit) clears the token without any server call. `ApiService._performLogout()` uses `storage.deleteAll()` on 401, which is the only place all secure entries are removed.

**Impact**
- Offline users stay logged in against their intent; shared-device users remain exposed.
- Stale FCM registration remains associated with the account, so notifications can continue arriving after "logout".
- Incomplete cleanup can leave stale flags that affect routing/auth state on next launch.

**Remediation**
1. Always clear local session state in a `finally` block, regardless of server response; treat server logout as best-effort.
2. Call `CacheHelper.clearUserData()` plus removal of `fcmToken`/`fcmTokenSynced`/`requiresOtp`/`isActive`, and delete all app-owned secure-storage keys, not just `userToken`.
3. Unsubscribe from FCM topics / call backend to unregister the device token on logout and account deletion.
4. Ensure the server revokes the token (see B-02).

**Status — client-side remediated (2026-11-30):** `ProfileCubit.logout()` still attempts `POST /logout`, but now clears the local session before emitting a terminal state whether the server succeeds, fails, or throws. `_clearSession()` deletes all secure-storage entries and the auth/OTP/FCM flags, and `logout_dialog.dart` navigates to login on both `LogoutSuccessState` and `LogoutErrorState`. Items 3–4 remain backend work: there is no device-token unregistration endpoint in the client and token revocation is server-side (B-02).

---

### F-08 — Change-password flow uses the access token as `reset_token` and ignores the old password
**Severity: Medium** · **Category: Authentication & session management**

**Location**
- `lib/features/changePassword/data/repos/change_password_repo_imple.dart:20-33`
- `lib/features/changePassword/presentation/view_model/change_password_cubit.dart:29-45`
- `lib/features/changePassword/presentation/views/widgets/change_password_button.dart:25-36`

**Technical explanation**
The UI collects `oldPassword`, but the repository explicitly ignores it for the network request and sends:
```text
email        = CacheHelper.getData('email')
reset_token  = CacheTokenManger.userToken     // the bearer access token
new_password / confirm_new_password
```
The source comment states this is what the server expects. Regardless, this conflates two distinct credentials: a long-lived session token is re-used as a password-reset capability, and the token is duplicated into a request body (also printed by the debug interceptor, see F-03). The old password provides no server-side authentication value. On success, `clearUserData()` is fire-and-forget (`CacheTokenManger.clearUserToken()` not awaited) and does not clear all local keys.

**Impact**
- If the backend treats `reset_token` as a standalone reset capability, anyone possessing the access token can change the account password without knowing the current one — including a token stolen from logs (F-03), backup (F-05) or MITM (F-04).
- No visible other-session revocation on the client; password change may not invalidate existing sessions unless the backend does so.

**Remediation**
1. Confirm backend semantics. Prefer requiring the current password with server-side verification, or issue a dedicated short-lived, single-use reset token.
2. Never place the bearer token in a body field when it is already supplied in the `Authorization` header.
3. Ensure backend revokes all other sessions/tokens on password change and sends a notification to the user.
4. Await all cleanup operations and clear every session-related key.

---

### F-09 — Top-up amount validation accepts negative and zero values
**Severity: Medium (client-side confirmed; backend impact requires verification)** · **Category: Payment & business logic**

**Location**
- `lib/features/packages/presentation/views/transfer_view.dart:78-85`
- `lib/features/PaymentBalance/data/repos/wallet_repos_imple.dart:37-63`

**Technical explanation**
Validation is only `amount!.isEmpty || double.tryParse(amount) == null`. A value such as `-100`, `0`, `1e309` (parsed as `inf`/null depending on platform) or `0.001` passes the client check and is posted verbatim as the `amount` multipart field to `wallet/top-up`. There is no minimum, maximum, currency or precision validation, and no idempotency key on the request.

**Impact**
- If the backend fails to enforce `amount > 0` and bounds, an attacker could manipulate wallet balance (negative credit/debit, rounding exploits) or flood the system with micro-deposits.
- Duplicate submissions are possible because no idempotency key is sent; double-crediting can occur if the backend is not idempotent.

**Remediation**
1. Client (UX only): require `amount > 0`, enforce min/max and 2-decimal precision.
2. **Server (authoritative):** validate bounds, derive any pricing/bonus server-side, require an idempotency key per submission, and reconcile credits against an approved payment/transfer record before crediting the wallet.
3. Confirm payment status only via backend confirmation/webhook — never via the app's "success" state.

---

## 4. Potential risks / backend verification required

These items **cannot be confirmed from the Flutter source alone**. They must be validated against the API implementation before being classified as vulnerabilities.

| ID | Area | What to verify on the backend | Client evidence |
|---|---|---|---|
| B-01 | Authentication bypass / guest mode | All data and actions that `GuestGuard` gates must be enforced by server-side authorization on the Bearer token. `GuestGuard.requireLogin()` is UX only. | `lib/core/utils/guest_guard.dart:38-50`; many call sites |
| B-02 | Token expiration & revocation | Is there token expiry, a revocation/denylist, and logout invalidation? Client has no refresh flow (`StorageKeys.refreshToken` unused) and logs out on any 401. | `end_points.dart` / `api_service.dart:64-75`; `storage_keys.dart:7` |
| B-03 | OTP generation & verification | OTP must be server-generated, random (>=6 digits), single-use, short-lived, IP/account rate-limited, with attempt lockout. Client accepts any/blank OTP (no `validator` on `PinCodeTextField`; `formKey.validate()` passes blank input). | `pin_code_text_field_widget.dart:32-63`; `otp_button.dart:100-110` |
| B-04 | Payment confirmation & order status | `subscriptions/checkout`, `wallet/top-up`, receipts and subscription activation must be server-validated; client receives only final status. `makePurchase` endpoint exists but is unused. No client-trusted price is sent for packages — good. | `packages_repos_imple.dart:63-92`; `transfer_view.dart:103-114` |
| B-05 | Notification payload sensitivity | FCM `data` fields are displayed verbatim and re-encoded as notification payload. Server must not place PII, OTPs, balances or payment details in push payloads. | `notification_service.dart:87-136` |
| B-06 | Payments feature flag | `ProfileCubit.paymentsEnabled` defaults to `true` when profile is not loaded. Server must independently enforce payment availability. | `profile_cubit.dart:51-54`; `transfer_view.dart:71-77` |

---

## 5. Low-severity findings

### F-10 — Deep links / external URLs launched without allowlist
**Location:** `lib/features/home/presentation/views/home_widgets/banner_link.dart:9-18`, `home_banner_slider.dart:33-34`, `lib/features/legalContent/presentation/views/legal_content_widgets/legal_content_view_body.dart:87-104`, `chat_message_bubble.dart` image rendering.
Server-controlled banner links and HTML links are launched with `url_launcher` in the external browser without scheme/host allowlisting; `BannerLink.normalizeUrl()` prepends `https://` to any host. Remote chat images are auto-loaded from arbitrary URLs via `CachedNetworkImage`. If backend content is compromised, users can be redirected to phishing sites or remote images can be used for tracking. No in-app WebView or JavaScript execution was found — this limits impact. **Remediation:** allowlist `https` + approved domains, sanitize server HTML, avoid auto-loading untrusted remote images (or proxy them).

### F-11 — Clipboard usage (intended UX, monitored)
**Location:** `transfer_method_card.dart:204`, `phone_numbers_dialog.dart:129`, `instapay_sheet.dart:138`, `chat_view.dart:148`, `help_support_view_body.dart:24`.
Only payment account numbers, phone numbers, support email and chat messages are copied. **No token/password/OTP is written to the clipboard.** No remediation needed; avoid adding sensitive values to clipboard in future.

### F-12 — OTP input not validated client-side
**Location:** `pin_code_text_field_widget.dart:32-63`, `otp_button.dart:100-110`.
No `validator` on the PIN field, `beforeTextPaste` accepts anything, so blank/partial OTP can be submitted. Server-side rate limiting is mandatory (B-03). **Remediation:** require exactly 6 digits; reject non-numeric paste.

### F-13 — Firebase / Shorebird public configuration present in source
**Location:** `lib/firebase_options.dart`, `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist`, `shorebird.yaml`, `firebase.json`.
These contain Firebase **public** API keys/project identifiers and a Shorebird `app_id` (explicitly documented as non-secret). **No private keys, client secrets or OAuth client secrets were found** (`oauth_client` is empty). Risk is misconfiguration rather than leakage: ensure Firebase API key restrictions and correct Firestore/Storage security rules (no Firestore usage found in the app). Do not reproduce key values in documentation.

### F-14 — iOS release signing identity appears to be development
**Location:** `ios/Runner.xcodeproj/project.pbxproj:471,597,655` (`"CODE_SIGN_IDENTITY[sdk=iphoneos*]" = "iPhone Developer"` at project level), target Release config (`97C14707`) does not override identity/style. `Release.xcconfig` includes no signing override.
**Impact:** possible release-IPA signing with a development certificate instead of Apple Distribution. **Remediation:** verify the actual archive in CI; set `CODE_SIGN_IDENTITY = "Apple Distribution"` and `CODE_SIGN_STYLE = Manual` with a production provisioning profile for Release/Profile, or confirm that `flutter build ipa --export-options-plist` overrides it.

### F-15 — FCM token and user email stored unencrypted in SharedPreferences
**Location:** `get_device_token.dart:48,84`, `device_token_sync.dart:66,91`, `login_cubit.dart:63`, `otp_cubit.dart:56`, `register_cubit.dart:100`.
`SharedPreferences` is unencrypted XML/plist. The auth token is correctly in `FlutterSecureStorage`; FCM token and email are not. Combined with F-05 these values can be backed up. **Remediation:** move them into `FlutterSecureStorage` or encrypt before persisting.

### F-16 — No explicit `android:exported="false"` review needed, but manifest lacks hardening flags
**Location:** `android/app/src/main/AndroidManifest.xml`.
Only `MainActivity` is exported (required for the launcher), with a MAIN/LAUNCHER filter — no custom deep-link intent filters, services, receivers or providers are exported. Permissions are minimal (`INTERNET`, `POST_NOTIFICATIONS`). No `networkSecurityConfig` or backup flags (covered in F-04/F-05). **Remediation:** add the network-security-config reference and backup restrictions; keep exported components at their current minimum.

### F-17 — Outdated dependencies
**Location:** `pubspec.yaml`, `pubspec.lock`, output of `dart pub outdated`.
Examples: `firebase_core 4.15.0 → 5.2.0`, `firebase_messaging 16.7.0 → 17.1.0`, `firebase_crashlytics 5.4.0 → 6.1.0`, `flutter_bloc 8.1.6 → 9.1.2`, `flutter_local_notifications 20.1.0 → 23.0.4`, `cached_network_image 3.4.1 → 4.0.7`, `image_picker 1.2.3 → 1.2.4`, `url_launcher 6.3.2 → 6.3.3`, `html 0.15.6` pinned via `dependency_overrides`.
No known critical CVE was confirmed from static review; `dart pub audit` is unavailable in this SDK. **Remediation:** upgrade in staged branches with regression tests; remove the `html` override by upgrading `flutter_html`; enable automated dependency advisories (Dependabot / GitHub Advisory Database).

### F-18 — Incomplete `fullFilePath` usage in multipart upload filename
**Location:** `packages_repos_imple.dart:80`, `wallet_repos_imple.dart:56`.
`filename: receiptPath.split('/').last` assumes `/` separators; on Windows pickers the value may contain `\`. This is a correctness/robustness issue that could cause uploads to fail or carry an unexpected filename. Low security impact; normalize with `path.basename()` and generate a server-side-safe filename.

---

## 6. Positive observations / controls confirmed

| ID | Observation |
|---|---|
| O-01 | **Secure token storage:** the live bearer token is stored via `CacheTokenManger` → `FlutterSecureStorage` (`cache_token.dart`, `secure_storage_service.dart`). A one-time migration (`token_migration.dart`) moves any legacy plaintext `SharedPreferences` token and deletes the old copy. First-run cleanup wipes secure storage and user data. |
| O-02 | **HTTPS enforced for live traffic:** `EndPoints.baseUrl` is `https://…`; no certificate validation is disabled anywhere (`badCertificateCallback` / `verifyNone` not found). iOS ATS has no exceptions and Android has no cleartext-permitted override. |
| O-03 | **Obfuscation/minification enabled:** `android/app/build.gradle.kts:44-45` sets `isMinifyEnabled = true` and `isShrinkResources = true` (R8). iOS Release uses `SWIFT_OPTIMIZATION_LEVEL = "-O"` and whole-module compilation. |
| O-04 | **No WebView / JS bridge:** `flutter_html` is used only to render server-provided legal HTML; there is no `webview_flutter` dependency and no `JavascriptMode.unrestricted`. No injection sink found. |
| O-05 | **Lint/static analysis clean; minimal permissions; no committed keystore or private API keys.**

---

## 7. Prioritized remediation plan

| Priority | Action | Findings | Effort |
|---|---|---|---|
| P0 (immediate) | Replace Android debug signing with a protected release signing config; rotate key if already distributed | F-01 | Low |
| P0 | Eliminate all unguarded `debugPrint` calls and add a CI guard; fix the inaccurate release report | F-02, F-03 | Low |
| P1 | Implement certificate/public-key pinning (Android NSC + iOS adapter) with backup pins | F-04 | Medium |
| P1 | Make logout fail-safe and complete; unregister FCM token on logout/account deletion | F-07 | Medium |
| P1 | Clarify/fix change-password semantics; revoke sessions server-side | F-08 | Medium |
| P1 | Enforce positive, bounded amounts and idempotency for wallet top-up (server-side) | F-09 | Medium |
| P2 | Disable Android backups / exclude sensitive preferences; move FCM token & email to secure storage | F-05, F-15 | Low |
| P2 | Add root/jailbreak + Play Integrity / App Attest signals (defense-in-depth) | F-06 | High |
| P2 | Verify backend controls B-01…B-06; add OTP length validation and URL allowlists | B-01…B-06, F-10, F-12 | Medium |
| P3 | Upgrade dependencies, remove `html` override, configure Firebase restrictions, verify iOS distribution signing | F-13, F-14, F-17 | Medium |

---

## 8. Retesting plan (after fixes)

No application code was changed during this audit, so **retest results are not yet available**. Use the following checklist once remediations are applied:

1. **F-01:** Build a release APK and verify signing certificate with `apksigner verify --print-certs app-release.apk`; confirm it is not `androiddebugkey`.
2. **F-02/F-03:** `grep -R "debugPrint(" lib` returns only `core/extensions/log.dart`; run a release build with logcat/console attached and exercise login, OTP, chat, payments — confirm no headers, bodies, tokens, URLs or PII appear.
3. **F-04:** Attempt a request through a proxy with a user-installed CA; confirm it fails (pin rejection). Confirm plain HTTP to the API host is blocked. Confirm backup pins still work after simulated primary-pin rotation.
4. **F-05:** Take an ADB/cloud backup of a release build; verify no app preferences are restored; confirm `allowBackup=false` in merged manifest.
5. **F-07:** Force offline mode, tap Logout, confirm the token is removed from secure storage and the app returns to login; confirm backend token revocation and FCM unregistration on a successful logout.
6. **F-08:** Change password with an incorrect old password; confirm the server rejects it (if old-password verification is adopted) and that all other sessions are invalidated.
7. **F-09:** Submit `-1`, `0`, very large and duplicate top-up amounts; confirm server rejection and no duplicate crediting (idempotency key).
8. **F-12/B-03:** Submit blank/partial OTP; confirm client rejection and server-side rate limiting/lockout.
9. **F-14:** Produce a release IPA and inspect `codesign -dvvv` / provisioning profile to confirm Apple Distribution signing.
10. **Regression:** `flutter analyze`, full test suite, and a limited smoke test of auth + payment flows after dependency upgrades.

---

## 9. Closing notes

- All critical operations — authentication decisions, session validity, OTP verification, payment amounts/status, subscription activation, coupon/discount handling and order status — **must be enforced and validated by the backend**. Client-side checks in this app are UX aids only; this report intentionally does not rely on them.
- SSL/TLS certificate validation must remain enabled. The pinning recommendations in F-04 add validation; they do not weaken it.
- No production or destructive testing was performed, and no application source was modified during this initial audit.
