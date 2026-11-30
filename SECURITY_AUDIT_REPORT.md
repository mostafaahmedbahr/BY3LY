# BY3LY Flutter Mobile Application — Security Audit Report

**Audit date:** 2026-11-30
**Re-review date:** 2026-11-30 (post-remediation) — this is the updated, current version of the report.
**Target:** BY3LY Flutter app (`lib/`, `android/`, `ios/`, `pubspec.yaml`, `pubspec.lock`)
**Auditor:** Static source review + local tool verification (no production/destructive testing performed)
**Frameworks referenced:** OWASP MASVS / MASTG (mobile), OWASP ASVS (API/auth concepts)

> **Important:** The initial audit did not modify application code. The developer subsequently changed it (commits `877798a`, `2e13360`, `d95f3f0`, `a5a437a`); this re-review covers those changes, and every affected finding now carries a **Status** line. No API keys, tokens, or credentials are reproduced in this document — only their file locations are referenced. Findings that can only be confirmed with the backend are explicitly separated into a "Potential risks / backend verification" section.

---

## 1. Executive summary

The application implements several good security foundations: the bearer token is stored in `FlutterSecureStorage` (with a migration away from legacy plaintext storage), HTTPS is used for all live API traffic, Android R8 minification is enabled, iOS ATS is not weakened, logging is wrapped in `kDebugMode` checks, there is no in-app WebView, `flutter analyze` reports **no issues**, and **all 433 tests pass**.

**Re-review outcome (2026-11-30).** The developer remediated four findings:

- **F-01 (High) — closed.** Release builds now use a dedicated release signing config backed by a git-ignored keystore (verified alias `by3ly`, not `androiddebugkey`).
- **F-02 (Medium) — closed.** Every direct `debugPrint` was replaced with a `kDebugMode`-gated helper; release builds no longer emit these logs.
- **F-07 (Medium) — closed client-side.** Logout always clears the local session and navigates to login on both server success and failure; an offline-logout test was added.
- **F-09 (Medium) — client-side closed, server work remains.** Amount validation now rejects zero/negative/malformed/out-of-range values, enforces 2 decimals and an idempotency key, and blocks double submits. Backend enforcement is specified in `docs/wallet_top_up_server_contract.md` but cannot be verified from this repo.
- **F-03 (Low) — closed.** All credentials/PII were removed from log statements (bearer tokens, passwords/OTP, FCM/APNS tokens, signed chat URLs, full BLoC states and response bodies); `PrettyDioLogger` and a stray raw token `debugPrint` were removed, and a CI guard now forbids direct `debugPrint` calls outside the gated helpers.
- **F-10 (Low) — closed client-side.** Banner and HTML links are gated by an HTTPS + exact-host allowlist (`lib/core/utils/external_link_guard.dart`, `docs/external_links_allowlist.md`); backend link sanitization remains a server responsibility.
- **F-04 — closed client-side.** Dio now trusts only two bundled CA anchors (primary + backup); Android NSC adds a two-pin SPKI set; a versioned remote manifest supports rotation without disabling the app. `docs/certificate_pinning.md` documents the contract and tests. Backend deployment of the manifest endpoint and device-level proxy tests remain pending.

Still open: **no Critical or High**, three Medium (F-06, F-08, and the backend half of F-09), the remaining Low items, and all backend-verification items. F-04 was remediated on 2026-11-30 at the client layer (Dart TLS anchors + Android NSC), with backend manifest deployment and device-level proxy testing still pending. F-05/F-15 were remediated on 2026-11-30 (secure storage + Android backup rules).

### Severity summary (open items after re-review)

| Severity | Open count | IDs / notes |
|---|---|---|
| Critical | 0 | — |
| High | 0 | F-01 closed (release signing fixed) |
| Medium | 3 | F-06, F-08, F-09 (backend enforcement) |
| Low | 7 | F-11 … F-14, F-16 … F-18 |
| Informational / positive | 5 | O-01 … O-05 |
| Requires backend verification | 7 | B-01 … B-07 |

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

### Re-review verification performed (2026-11-30)

| Check / command | Result |
|---|---|
| `git show` of `877798a`, `2e13360`, `d95f3f0`, `a5a437a` | All four remediation commits reviewed line by line |
| `grep -R "debugPrint(" lib` | **3 matches**, all inside `lib/core/extensions/log.dart` and gated by `kDebugMode` (F-02 closed) |
| `keytool -list -keystore android/app/by3ly-keystore.jks` | 1 entry, alias `by3ly` (SHA-256 `4F:96:A2:B1:C9:D2:61:27:51:B6:09:12:08:DA:A1:77:07:91:F4:E4:98:1E:EE:A7:F4:39:D0:B2:E1:0E:51:06`), **not** `androiddebugkey` (F-01 closed) |
| `git check-ignore -v android/key.properties android/app/by3ly-keystore.jks` | Both ignored via `android/.gitignore` (lines 12 and 14); neither is committed |
| `flutter analyze --no-fatal-infos --no-fatal-warnings` | **No issues found** (6.6s) |
| `flutter test` | **All 433 tests passed**, including new offline-logout, amount-validation and idempotency-key tests |

### Second re-review verification (F-05 / F-15, 2026-11-30)

| Check / command | Result |
|---|---|
| `flutter analyze --no-fatal-infos --no-fatal-warnings` | **No issues found** |
| `flutter test` | **All 446 tests passed**, including 4 new secure-storage/migration tests |
| Review of `CacheHelper` / `SecureCache` | All sensitive keys routed to `FlutterSecureStorage`; `SharedPreferences` keeps only non-sensitive preferences; legacy plaintext copied to secure store then deleted |
| Review of `AndroidManifest.xml` + `res/xml/*` | `allowBackup=false`, `fullBackupContent` and `dataExtractionRules` exclude all app-data domains |

### Limitations
- **Backend source/code is not in scope/repository.** All statements about token expiration, revocation, OTP generation, rate limiting, payment confirmation, idempotency and authorization are marked as "requires backend verification".
- No built **APK/IPA** was present in the workspace, so MobSF / apktool / class-dump dynamic inspection was not performed. Findings are from source and build configuration.
- No destructive tests, no tests against production, no interception of live traffic.

---

## 3. Findings (original severity + current status)

### F-01 — Android release build signed with the debug keystore — ✅ REMEDIATED
**Severity: High (original) / Closed** · **Category: Application integrity / reverse engineering**

> **STATUS (2026-11-30): REMEDIATED.** `android/app/build.gradle.kts` now loads `android/key.properties` into a `signingConfigs.release` block and points `buildTypes.release.signingConfig` at it. Verified locally: `android/key.properties` and `android/app/by3ly-keystore.jks` are both git-ignored (not committed), and the keystore contains alias `by3ly` with SHA-256 fingerprint `4F:96:A2:B1:C9:D2:61:27:51:B6:09:12:08:DA:A1:77:07:91:F4:E4:98:1E:EE:A7:F4:39:D0:B2:E1:0E:51:06` — not `androiddebugkey`. Residual hardening: the password in `key.properties` is plaintext and short (value intentionally not reproduced here) — keep it out of VCS/CI logs, rotate to a strong password, migrate the JKS to PKCS12, and back the keystore up securely (losing it breaks future updates). If a debug-signed build was already distributed, a key upgrade with the store is still required.

**Location (original finding; now changed)**
- `android/app/build.gradle.kts:38-49` — previously `buildTypes.release.signingConfig = signingConfigs.getByName("debug")` with an explicit TODO comment. Starting at line 1 the file now imports `FileInputStream`/`Properties`, loads `key.properties`, defines `signingConfigs.release`, and uses it for `buildTypes.release`.

**Technical explanation (original finding)**
Before remediation, the release variant was deliberately signed with Flutter's debug signing config. The Android debug keystore uses the well-known alias `androiddebugkey` and password `android`, and is generated locally by the Android SDK/Flutter tooling. Anyone can reproduce this signing identity. A production APK signed with it provides no authenticity guarantee and can be replaced by a maliciously modified APK that carries the same signature (where the update path permits it). It also prevents proper key rotation and invalidates integrity signals such as Play App Signing/Play Integrity assumptions if the app is sideloaded.

**Impact**
- Attacker can distribute a modified "BY3LY" APK that appears to come from the same publisher.
- Loss of non-repudiation and update-security; users cannot distinguish genuine from tampered builds.

**Proof of concept (safe, static; no longer reproducible)**
Originally, `android/app/build.gradle.kts` lines 46-48 contained the TODO and `signingConfig = signingConfigs.getByName("debug")`. **These lines have been replaced** with the release signing config, so the original PoC no longer applies.

**Remediation (applied on 2026-11-30)**
1. Generate a dedicated release/upload keystore; store it outside the repository (CI secret / secure keystore service).
2. Add a `signingConfigs.release` block reading keystore path, store password, key alias and key password from environment variables or `keystore.properties` (git-ignored).
3. Point `buildTypes.release.signingConfig` to the new config; enable Play App Signing for Play distribution.
4. If a version signed with the debug key has already been distributed, coordinate a key upgrade with the store.

---

### F-02 — Raw `debugPrint` calls remain and write to logs in release builds — ✅ REMEDIATED
**Severity: Medium (original) / Closed** · **Category: Data leakage / logging**

> **STATUS (2026-11-30): REMEDIATED.** Commit `877798a` replaced every direct `debugPrint` with `logError`/`logWarning`/`logSuccess` from `lib/core/extensions/log.dart`; those helpers call `debugPrint` only inside `if (kDebugMode)`. `grep -R "debugPrint(" lib` now returns **3 matches, all in `core/extensions/log.dart`**. The claim in `BY3LY_FINAL_RELEASE_REPORT.md` about zero prints in Release is now accurate. A CI grep/lint gate to prevent regressions is still recommended (see F-03).

**Location (original finding; representative of 40+ unguarded calls before the fix)**
- `lib/features/chat/presentation/views/chat_widgets/chat_message_bubble.dart:198-209` — logs the full raw and resolved image URL from chat messages.
- `lib/features/login/presentation/view_model/login_cubit.dart:61` — logs secure-storage exception detail.
- `lib/core/notifications/app_notifications.dart:30,41,60,72,113,126,136` and `lib/core/notifications/notification_service.dart:103` — FCM message IDs and error details.
- `lib/features/advertisements/data/repos/advertisements_repos_imple.dart`, `statistics_repos_imple.dart`, `privacy_repo_imple.dart`, `legal_content_repos_imple.dart`, `product_details_repo_imple.dart`, `chat_repository_impl.dart`, `support_chat_repository_impl.dart`, `help_support_cubit.dart:27,32`, etc. — error strings, stack traces, URIs.

**Technical explanation**
Flutter's own documentation states: *"The `debugPrint` function logs to console even in release mode. As per convention, calls to `debugPrint` should be within a debug mode check or an assert."* Before the fix, many prints had been converted into gated `logError/logSuccess/logWarning` helpers (`lib/core/extensions/log.dart`), but a large number of direct `debugPrint` calls remained and `BY3LY_FINAL_RELEASE_REPORT.md`'s "zero prints in Release" claim was inaccurate. **This has now been corrected** by routing all remaining calls through the gated helpers.

The most sensitive case was chat image URLs: they come from server/P2P message content and may contain signed URLs or tokens in query strings; before the fix these were emitted to `logcat` / the iOS console in production. `DioException.toString()` in the pinned Dio version does not include headers/body by default, so bearer tokens were not leaked by those particular error logs — but URLs, identifiers and backend error detail were. **After the F-02 fix these became debug-only, and F-03 now redacts them as well** (URLs are reduced to scheme/host/path).

**Impact**
- Sensitive URLs / identifiers readable from device logs via ADB, third-party log readers on older Android, or device management tooling.
- Information disclosure that aids reconnaissance; potential exposure of signed asset URLs.

**Proof of concept (safe, static)**
Flutter SDK source `packages/flutter/lib/src/foundation/print.dart` documents release logging; compare with the raw call sites above. No device needed.

**Remediation (items 1 and 4 applied; 2–3 remain open)**
1. ✅ Replace every direct `debugPrint` with the existing `logError/logWarning/logSuccess` helpers or wrap in `if (kDebugMode)`.
2. ✅ Never log full URLs, message payloads, exception objects or stack traces — redaction is now enforced by `lib/core/utils/log_redactor.dart` (F-03).
3. ❌ Add a CI/lint check (custom analysis rule or grep gate) forbidding `debugPrint(` outside `core/extensions/log.dart`.
4. ✅ Correct the claim in `BY3LY_FINAL_RELEASE_REPORT.md` (now accurate).

---

### F-03 — Bearer token, passwords, OTP and PII printed in debug builds
**Severity: Low (downgraded from Medium; debug builds only)** · **Category: Sensitive data exposure in logs**

> **STATUS (2026-11-30): REMEDIATED.** Central redaction helpers now exist in `lib/core/utils/log_redactor.dart` (`redact`, `redactMap`, `redactString`, `maskSecret`, `safeUrl`). The API interceptor logs only method/endpoint/status and redacted metadata — never headers, request bodies, response bodies, or raw URIs with query strings. `PrettyDioLogger` was removed (and its dependency dropped). The BLoC observer logs only type names, startup/FCM/APNS tokens are masked, and chat logs no longer print message bodies or signed URLs. A stray `debugPrint(CacheTokenManger.userToken)` in stale Dart files under `android/app/src/main/res/profile/` was removed. A CI grep guard forbids any direct `debugPrint(` outside `lib/core/extensions/log.dart`. Eight new unit tests cover the redaction logic; `flutter analyze` is clean and all 460 tests pass.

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

**Remediation (applied)**
1. ✅ Added `lib/core/utils/log_redactor.dart` and routed every sensitive log through it: credentials in maps/strings are replaced with `[REDACTED]`, tokens shown only as `abcd…wxyz`, and URLs reduced to scheme/host/path.
2. ✅ `api_service.dart` now logs method + endpoint (no query), redacted headers/data/query and status code; response bodies, error request URIs and `PrettyDioLogger` were removed (dependency dropped from `pubspec.yaml`).
3. ✅ `bloc_observer.dart` logs only runtime types for events/transitions/states (errors are redacted), so auth models carrying `user.token` can never be printed.
4. ✅ Startup token, FCM/APNS token and chat message/image logs are masked or metadata-only.
5. ✅ Added a CI guard in `.github/workflows/flutter.yml` and 8 unit tests in `test/core/log_redactor_test.dart`.

---

### F-04 — No certificate pinning / no Android network security configuration — ✅ CLIENT REMEDIATED
**Severity: Medium (original) / Client-side closed** · **Category: API communication security**

> **STATUS (2026-11-30): CLIENT-SIDE REMEDIATED.** The app now pins the API TLS
> trust to two bundled CA certificates (Let's Encrypt YE1 intermediate as
> primary, ISRG Root YE as backup) by giving Dio an `HttpClient` built from a
> `SecurityContext(withTrustedRoots: false)`. User-installed CAs are therefore
> never trusted; normal chain, hostname and expiry validation remains enabled.
> A primary + backup SPKI pin-set and `cleartextTrafficPermitted="false"` were
> also added to `network_security_config.xml` for Android's native stack, and
> the stale commented HTTP endpoint was removed. An optional, strictly
> versioned remote pin manifest (`GET /api/security/pins`) allows adding
> rotation anchors without disabling the app. Nine new unit tests pass and the
> live endpoint was reachable through the pinned client. **Remaining work is
> backend/deployment only:** publish the pin-manifest endpoint and execute the
> device-level proxy/expiry checks in the retesting plan.

**Location (original finding; now changed)**
- `lib/core/app_services/remote_services/api_service.dart:19-95` — Dio is created with default `HttpClientAdapter`; no pinning or custom TLS validation is configured.
- `android/app/src/main/res/` — no `xml/network_security_config.xml` exists (directory absent).
- `lib/core/app_services/remote_services/end_points.dart:4` — live `baseUrl` is HTTPS; a legacy HTTP URL remains commented at line 3.

**Technical explanation**
HTTPS is used and certificate validation is **not** disabled (good), but the app trusts any CA trusted by the OS. On a device with a user-installed CA (common with corporate proxies, “https inspection”, or malware), an attacker can terminate TLS and read/modify bearer tokens, password/OTP submissions and payment data. Android's default `cleartextTrafficPermitted` is false for `targetSdk >= 28`, so cleartext is effectively disabled for the live endpoint, but this is implicit rather than enforced by an explicit config.

**Impact**
- Man-in-the-middle interception of session tokens and sensitive requests on hostile or misconfigured networks.
- No protection against malicious CA installation on compromised devices.

**Remediation (applied on 2026-11-30)**
1. ✅ Added `android/app/src/main/res/xml/network_security_config.xml` with `cleartextTrafficPermitted="false"` and a two-pin SPKI `pin-set` (leaf + YE1 intermediate) for `by3li.axeviadigital.com`; referenced via `android:networkSecurityConfig` and `android:usesCleartextTraffic="false"`.
2. ✅ Added Dart-layer pinning in `lib/core/security/certificate_pinning_io.dart`, which works on both Android and iOS. Flutter's `dart:io` traffic does **not** pass through Android's NSC, so this is the control that actually protects API calls. It uses a restricted `SecurityContext` with two CA anchors instead of an unconditional `badCertificateCallback`; TLS verification is not weakened.
3. ✅ Implemented rotation: `lib/core/security/pin_rotation_manager.dart` validates and caches a versioned remote manifest that can add anchors; expiry/rollback/bootstrap checks are covered by `test/core/certificate_pinning_test.dart`. Full contract in `docs/certificate_pinning.md`.
4. ✅ Removed the stale commented HTTP endpoint from `end_points.dart`.
5. ⚠️ Backend must deploy `GET /api/security/pins`; device-level proxy, cleartext and backup-anchor/expiry checks remain in the retesting plan.

---

### F-05 — Android backup not disabled; SharedPreferences can be extracted — ✅ REMEDIATED
**Severity: Medium (original) / Closed** · **Category: Secure local storage / Android**

> **STATUS (2026-11-30): REMEDIATED.** `CacheHelper` now routes email, FCM token and auth-state flags through `SecureCache` (FlutterSecureStorage + in-memory mirror), with one-time migration that deletes plaintext copies from SharedPreferences. The manifest sets `android:allowBackup="false"` plus `fullBackupContent` / `dataExtractionRules` that exclude every app-data domain for both cloud backup and device-to-device transfer. Four new tests cover secure writes, migration, cleanup and non-sensitive preferences; `flutter analyze` is clean and the full suite passes (446 tests). Device-level backup verification remains in the retesting plan.

**Location (original finding; now changed)**
- `android/app/src/main/AndroidManifest.xml:7-10` — `<application>` previously had no `android:allowBackup="false"`, no `android:dataExtractionRules`, no `android:fullBackupContent`.

**Technical explanation**
`android:allowBackup` defaults to `true`. On Android 12+ `dataExtractionRules` governs cloud/device-to-device transfer; on older versions `allowBackup` governs ADB backup. The app's `SharedPreferences` (`CacheHelper`) stores `fcmToken`, `fcmTokenSynced`, `email`, `isGuest`, `isActive`, `requiresOtp`, `language`, `firstRun` in plaintext XML. The live bearer token is correctly in `FlutterSecureStorage` (Android Keystore-backed), so it is not in this backup — but the FCM token and PII are.

**Impact**
- A backup restored to another device (or ADB backup on older devices) exposes the user's email and FCM registration token.
- Combined with F-15 and a leaked Firebase server key, this enables targeted notification phishing.

**Remediation (1–2 applied; 3 remains a device-level check)**
1. ✅ Set `android:allowBackup="false"` and added `android:dataExtractionRules` / `android:fullBackupContent` files excluding `root`, `database`, `sharedpref` and `external` for cloud backup and device transfer.
2. ✅ Moved `email`, `fcmToken`, `fcmTokenSynced`, `isGuest`, `isActive`, `requiresOtp` (and legacy PII keys) into `FlutterSecureStorage` via `lib/core/app_services/local_services/secure_cache.dart` (see F-15).
3. ⚠️ Verify by taking a local backup of a release build and confirming no app data is included.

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

### F-07 — Logout is not fail-safe and session cleanup is incomplete — client side REMEDIATED
**Severity: Medium (original) / client closed** · **Category: Authentication & session management**

**Location**
- `lib/features/profile/presentation/view_model/profile_cubit.dart:79-93` and `:112-119`
- `lib/features/profile/presentation/views/profile_widgets/logout_dialog.dart:13-32`
- `lib/core/shared_cubits/auth_cubit/auth_cubit.dart:44-50`

**Technical explanation (original finding)**
Before the fix, `ProfileCubit.logout()` cleared local session data **only after** the server logout returned success. On `LogoutErrorState` (offline, timeout, 5xx) the token remained in secure storage and in memory, and the UI only showed a toast — the user could not log out. `_clearSession()` removed `userToken`, `isGuest` and `email`, but left `fcmToken`, `fcmTokenSynced`, `requiresOtp`, `isActive` and other secure-storage entries. `AuthCubit.logout()` (used by guest exit) clears the token without any server call. `ApiService._performLogout()` uses `storage.deleteAll()` on 401. **The local cleanup and UI navigation are now fixed** (see Status below); only backend unregistration/revocation is outstanding.

**Impact**
- Offline users stay logged in against their intent; shared-device users remain exposed.
- Stale FCM registration remains associated with the account, so notifications can continue arriving after "logout".
- Incomplete cleanup can leave stale flags that affect routing/auth state on next launch.

**Remediation (items 1–2 applied; 3–4 remain open)**
1. ✅ Always clear local session state regardless of server response; treat server logout as best-effort.
2. ✅ `CacheHelper.clearUserData()` plus removal of `fcmToken`/`fcmTokenSynced`/`requiresOtp`/`isActive` and all app-owned secure-storage keys.
3. ❌ Unsubscribe from FCM topics / call backend to unregister the device token on logout and account deletion.
4. ❌ Ensure the server revokes the token (see B-02).

**Status — client-side remediated (2026-11-30):** `ProfileCubit.logout()` still attempts `POST /logout`, but now catches errors/throws, clears the local session in all paths **before** emitting a terminal state, and shows an informative toast instead of blocking the user. `_clearSession()` now wipes `CacheTokenManger.userToken`, all secure-storage entries (`SecureStorageService.instance.deleteAllData()`), `CacheHelper.clearUserData()`, and the `isGuest`, `email`, `isActive`, `requiresOtp`, `fcmToken`, `fcmTokenSynced` flags. `logout_dialog.dart` syncs `AuthCubit`, resets navigation and routes to login on **both** `LogoutSuccessState` and `LogoutErrorState`. Verified by the new `profile_test.dart` cases, including "failed server logout still navigates to login"; full suite passes (433 tests). Items 3–4 remain backend work: there is no device-token unregistration endpoint in the client and token revocation is server-side (B-02).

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

### F-09 — Top-up amount validation accepts negative and zero values — client side REMEDIATED
**Severity: Medium (original; now backend-only)** · **Category: Payment & business logic**

> **STATUS (2026-11-30): CLIENT-SIDE REMEDIATED; SERVER ENFORCEMENT STILL REQUIRED.** Commit `2e13360` added `lib/features/PaymentBalance/data/validators/top_up_amount.dart`, which rejects empty, negative, zero, sub-`1.00`, over-`100000.00`, malformed and exponent/`NaN`/`Infinity` amounts, allows at most 2 fraction digits, and normalizes to a fixed 2-decimal wire string. `transfer_view.dart` shows localized errors; `WalletCubit` re-validates, blocks concurrent double submits, and generates a random 32-hex idempotency key that is reused on retry of the same request fingerprint; `WalletRepoImpl` re-validates as a last line of defence and sends both `Idempotency-Key` (header, via the new optional `headers` parameter of `ApiService.postData`) and `idempotency_key` (form field). New tests cover all of this and pass. `docs/wallet_top_up_server_contract.md` documents the mandatory backend controls (amount bounds, decimal handling, method/receipt/reference checks, `UNIQUE(user_id, idempotency_key)`, transaction + row lock, webhook-confirmed crediting, rate limiting). Backend implementation cannot be verified from this repository (B-07).

**Location (original finding; now changed)**
- `lib/features/packages/presentation/views/transfer_view.dart:78-85`
- `lib/features/PaymentBalance/data/repos/wallet_repos_imple.dart:37-63`

**Technical explanation**
Before the fix, validation was only `amount!.isEmpty || double.tryParse(amount) == null`. A value such as `-100`, `0`, `1e309` (parsed as `inf`/null depending on platform) or `0.001` passed the client check and was posted verbatim as the `amount` multipart field to `wallet/top-up`. There was no minimum, maximum, currency or precision validation, and no idempotency key. **All of these client-side gaps are now closed**; the remaining exposure is that the backend may still accept such values if it does not independently validate them.

**Impact**
- If the backend fails to enforce `amount > 0` and bounds, an attacker could manipulate wallet balance (negative credit/debit, rounding exploits) or flood the system with micro-deposits.
- Duplicate submissions were possible because no idempotency key was sent; double-crediting could occur if the backend was not idempotent. **Client-side duplicate submissions and key reuse are now handled**; the server must still honour `Idempotency-Key` (B-07).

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
| B-07 | Wallet top-up server controls (new after F-09 fix) | Enforce the contract in `docs/wallet_top_up_server_contract.md`: `1.00 ≤ amount ≤ 100000.00`, at most 2 decimals, decimal (not float) handling, valid method/receipt/reference, `Idempotency-Key` stored with `UNIQUE(user_id, idempotency_key)`, transaction + row lock, credit only after webhook/admin confirmation, and per-user rate limiting. | `lib/features/PaymentBalance/data/validators/top_up_amount.dart`; `wallet_cubit.dart`; `wallet_repos_imple.dart` |

---

## 5. Low-severity findings

### F-10 — Deep links / external URLs launched without allowlist — ✅ CLIENT REMEDIATED
**Location (original):** `lib/features/home/presentation/views/home_widgets/banner_link.dart`, `home_banner_slider.dart`, `lib/features/legalContent/presentation/views/legal_content_widgets/legal_content_view_body.dart`.
Server-controlled banner links and HTML links were launched with `url_launcher` in the external browser without scheme/host allowlisting; `BannerLink.normalizeUrl()` prepended `https://` to any host. If backend content is compromised, users could be redirected to phishing sites. No in-app WebView or JavaScript execution was found — this limits impact.

> **STATUS (2026-11-30): CLIENT-SIDE REMEDIATED.** Added `lib/core/utils/external_link_guard.dart`: only `https://` links with an exact allowlisted host (the `EndPoints.baseUrl` host + `by3li.com`), no user-info, no non-default port and no embedded whitespace are launchable. Banner normalization and legal-HTML `onLinkTap` both go through the guard; blocked links do nothing. `mailto:`/`tel:` targets are now restricted to app-owned constants, and `AddBalanceCubit` rejects caller-supplied phone numbers. 5 new guard tests + updated banner tests cover allow/deny cases; `flutter analyze` is clean and the full suite passes. Policy and the procedure for adding domains are documented in `docs/external_links_allowlist.md`. **Remaining:** backend must still store only vetted links/sanitized HTML, and server-side image-host restriction remains a backend responsibility.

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

### F-15 — FCM token and user email stored unencrypted in SharedPreferences — ✅ REMEDIATED
**STATUS (2026-11-30): REMEDIATED.** These call sites still use `CacheHelper`, but `CacheHelper` now routes the sensitive keys (`email`, `fcmToken`, `fcmTokenSynced`, `isGuest`, `isActive`, `requiresOtp`, plus legacy PII keys) to `SecureCache` → `FlutterSecureStorage`. Non-sensitive preferences (`language`, `firstRun`, `isDarkMode`) remain in `SharedPreferences`. Startup migration deletes legacy plaintext copies.

**Location:** `get_device_token.dart:48,84`, `device_token_sync.dart:66,91`, `login_cubit.dart:63`, `otp_cubit.dart:56`, `register_cubit.dart:100` — unchanged, now backed by secure storage.
`SharedPreferences` is unencrypted XML/plist. The auth token was already in `FlutterSecureStorage`; FCM token and email are now too, so neither can be extracted from a backup (see F-05). **Residual:** the values are still logged in debug builds (F-03) and can be read from device memory on a compromised device (F-06).

### F-16 — No explicit `android:exported="false"` review needed, but manifest lacks hardening flags
**Location:** `android/app/src/main/AndroidManifest.xml`.
Only `MainActivity` is exported (required for the launcher), with a MAIN/LAUNCHER filter — no custom deep-link intent filters, services, receivers or providers are exported. Permissions are minimal (`INTERNET`, `POST_NOTIFICATIONS`). No `networkSecurityConfig` or backup flags (covered in F-04/F-05). **Remediation:** add the network-security-config reference and backup restrictions; keep exported components at their current minimum.

### F-17 — Outdated dependencies
**Location:** `pubspec.yaml`, `pubspec.lock`, output of `dart pub outdated`.
Examples: `firebase_core 4.15.0 → 5.2.0`, `firebase_messaging 16.7.0 → 17.1.0`, `firebase_crashlytics 5.4.0 → 6.1.0`, `flutter_bloc 8.1.6 → 9.1.2`, `flutter_local_notifications 20.1.0 → 23.0.4`, `cached_network_image 3.4.1 → 4.0.7`, `image_picker 1.2.3 → 1.2.4`, `url_launcher 6.3.2 → 6.3.3`, `html 0.15.6` pinned via `dependency_overrides`.
No known critical CVE was confirmed from static review; `dart pub audit` is unavailable in this SDK. **Remediation:** upgrade in staged branches with regression tests; remove the `html` override by upgrading `flutter_html`; enable automated dependency advisories (Dependabot / GitHub Advisory Database).

### F-18 — Incomplete `fullFilePath` usage in multipart upload filename
**Location:** `packages_repos_imple.dart:80`, `wallet_repos_imple.dart:68` (line shifted after the F-09 fix).
`filename: receiptPath.split('/').last` assumes `/` separators; on Windows pickers the value may contain `\`. This is a correctness/robustness issue that could cause uploads to fail or carry an unexpected filename. Low security impact; normalize with `path.basename()` and generate a server-side-safe filename.

---

## 6. Positive observations / controls confirmed

| ID | Observation |
|---|---|
| O-01 | **Secure token storage:** the live bearer token is stored via `CacheTokenManger` → `FlutterSecureStorage` (`cache_token.dart`, `secure_storage_service.dart`). A one-time migration (`token_migration.dart`) moves any legacy plaintext `SharedPreferences` token and deletes the old copy. First-run cleanup wipes secure storage and user data. |
| O-02 | **HTTPS enforced and now pinned:** `EndPoints.baseUrl` is `https://…`; no certificate validation is disabled anywhere (`badCertificateCallback` / `verifyNone` not found). The Dio client now trusts only two bundled CA anchors (F-04). iOS ATS has no exceptions; Android has an explicit cleartext-denying network security config. |
| O-03 | **Obfuscation/minification enabled:** `android/app/build.gradle.kts:44-45` sets `isMinifyEnabled = true` and `isShrinkResources = true` (R8). iOS Release uses `SWIFT_OPTIMIZATION_LEVEL = "-O"` and whole-module compilation. |
| O-04 | **No WebView / JS bridge:** `flutter_html` is used only to render server-provided legal HTML; there is no `webview_flutter` dependency and no `JavascriptMode.unrestricted`. No injection sink found. |
| O-05 | **Lint/static analysis clean; minimal permissions; no committed keystore or private API keys.**

---

## 7. Prioritized remediation plan

| Priority | Action | Findings | Effort | Status (2026-11-30) |
|---|---|---|---|---|
| P0 (immediate) | Replace Android debug signing with a protected release signing config; rotate key if already distributed | F-01 | Low | ✅ Done — release keystore/config added, files git-ignored, alias verified. Still: rotate to a strong password, back up keystore, consider PKCS12, store key upgrade if debug-signed build shipped. |
| P0 | Eliminate all unguarded `debugPrint` calls and add a CI guard; fix the inaccurate release report | F-02, F-03 | Low | ✅ Done — all calls gated, secrets redacted, `PrettyDioLogger` removed, CI grep guard added; analyze clean, 454 tests pass. |
| P1 | Implement certificate/public-key pinning with primary + backup anchors and remote rotation | F-04 | Medium | ⚠️ Client done & tested (Dart anchors + Android NSC); backend pin endpoint + device proxy/expiry tests pending. |
| P1 | Make logout fail-safe and complete; unregister FCM token on logout/account deletion | F-07 | Medium | ⚠️ Client side done & tested; FCM unregistration + server revocation still backend work (B-02). |
| P1 | Clarify/fix change-password semantics; revoke sessions server-side | F-08 | Medium | ❌ Open |
| P1 | Enforce positive, bounded amounts and idempotency for wallet top-up (server-side) | F-09, B-07 | Medium | ⚠️ Client done & tested; backend contract written, implementation unverified. |
| P2 | Disable Android backups / exclude sensitive preferences; move FCM token & email to secure storage | F-05, F-15 | Low | ✅ Done — secure-backed `CacheHelper` + migration + Android backup rules; 4 new tests, analyze clean, 446/446 tests pass. Device backup verification still pending. |
| P2 | Add root/jailbreak + Play Integrity / App Attest signals (defense-in-depth) | F-06 | High | ❌ Open |
| P2 | Verify backend controls B-01…B-07; add OTP length validation and URL allowlists | B-01…B-07, F-10, F-12 | Medium | ⚠️ Partial — F-10 client allowlist done & tested (`docs/external_links_allowlist.md`); backend verification and OTP validation still open. |
| P3 | Upgrade dependencies, remove `html` override, configure Firebase restrictions, verify iOS distribution signing | F-13, F-14, F-17 | Medium | ❌ Open |

---

## 8. Retesting plan (after fixes)

**Partial re-test performed on 2026-11-30.** Static/local checks for F-01, F-02/F-03, F-07, F-09 and F-10 plus `flutter analyze` and the full `flutter test` suite have been executed (results below). Device-level and backend-dependent checks remain pending.

| # | Finding | Check | Status |
|---|---|---|---|
| 1 | F-01 | Build a release APK and verify signing certificate with `apksigner verify --print-certs app-release.apk`; confirm it is not `androiddebugkey`. | ⚠️ Static verification done (`keytool` alias/fingerprint + gradle source); **APK build/cert verify still pending**. |
| 2 | F-02/F-03 | `git grep -n "debugPrint(" -- '*.dart'` returns only `core/extensions/log.dart`; run a release build with logcat/console attached and exercise login, OTP, chat, payments — confirm no headers, bodies, tokens, URLs or PII appear. | ✅ Grep done (3 matches, all gated); CI guard + 8 redaction tests added. **Release logcat exercise still pending.** |
| 3 | F-04 | Attempt a request through a proxy with a user-installed CA; confirm it fails (pin rejection). Confirm plain HTTP to the API host is blocked. Confirm backup pins still work after simulated primary-pin rotation. | ⚠️ Static/local done: live pinned request succeeded, empty trust store rejected, SPKI hashes verified, 9 unit tests pass, NSC added. **On-device proxy/cleartext/expiry exercise and backend pin endpoint still pending.** |
| 4 | F-05 | Take an ADB/cloud backup of a release build; verify no app preferences are restored; confirm `allowBackup=false` in merged manifest. | ⚠️ Static done: manifest flags + rule files present, secure-backed storage and migration covered by 4 tests; **on-device backup restore check still pending**. |
| 5 | F-07 | Force offline mode, tap Logout, confirm the token is removed from secure storage and the app returns to login; confirm backend token revocation and FCM unregistration on a successful logout. | ⚠️ Covered by unit/widget tests (including failed server logout) and code review; **on-device + backend revoke/FCM unregistration pending**. |
| 6 | F-08 | Change password with an incorrect old password; confirm the server rejects it (if old-password verification is adopted) and that all other sessions are invalidated. | ❌ Not started (code unchanged). |
| 7 | F-09 | Submit `-1`, `0`, very large and duplicate top-up amounts; confirm server rejection and no duplicate crediting (idempotency key). | ⚠️ Client rejection, normalization, retry-key reuse, new-key-after-success and double-submit guard covered by new tests; **server rejection/idempotency pending**. |
| 8 | F-12/B-03 | Submit blank/partial OTP; confirm client rejection and server-side rate limiting/lockout. | ❌ Not started (client validation still absent). |
| 9 | F-14 | Produce a release IPA and inspect `codesign -dvvv` / provisioning profile to confirm Apple Distribution signing. | ❌ Not started. |
| 10 | F-10 | Tap banner/HTML links to `http://`, unknown domains and lookalike hosts; confirm nothing launches. Tap an allowlisted `https://` link and confirm it opens. | ✅ Guard unit tests (5 cases) + updated banner tests cover allow/deny; **on-device browser exercise still pending**. |
| 11 | Regression | `flutter analyze`, full test suite, and a limited smoke test of auth + payment flows after dependency upgrades. | ✅ `flutter analyze` clean; **460/460 tests pass**. Device smoke test after dependency upgrades still pending. |

---

## 9. Closing notes

- All critical operations — authentication decisions, session validity, OTP verification, payment amounts/status, subscription activation, coupon/discount handling and order status — **must be enforced and validated by the backend**. Client-side checks in this app are UX aids only; this report intentionally does not rely on them.
- SSL/TLS certificate validation must remain enabled. The pinning recommendations in F-04 add validation; they do not weaken it.
- No production or destructive testing was performed, and no application source was modified by the auditor during either the initial audit or this re-review.
- **Post-remediation note:** F-09's client-side validation, normalization and idempotency key are defence-in-depth only; the backend contract in `docs/wallet_top_up_server_contract.md` (B-07) must be implemented and tested before wallet top-ups can be treated as safe. The same applies to F-07's server-side token revocation and FCM unregistration.
- **Residual note:** F-02 and F-03 are closed (release logging gated; debug logging redacted with a CI guard). Keep release signing material out of version control and rotate the short keystore password.
