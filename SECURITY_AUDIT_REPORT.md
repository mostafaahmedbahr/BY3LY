# BY3LY — Security Audit Report

**Version:** 2.0 — clean re-audit of the current tree (no inherited per-finding status history)
**Date:** 2026-11-30
**Commit reviewed:** `c5dae95` (HEAD at time of review)
**Target:** Flutter client — `lib/`, `android/`, `ios/`, `pubspec.yaml`, `pubspec.lock`, CI workflow
**Method:** static source review + local tool verification. No production traffic, no destructive tests, no APK/IPA binary analysis.
**References:** OWASP MASVS / MASTG (mobile), OWASP ASVS (auth/API concepts)

> No API keys, tokens, passwords or other secret values are reproduced here — only file locations and non-secret verification results (e.g. keystore alias). Items that depend on server code are separated in §4 and are **not** presented as confirmed vulnerabilities.

---

## 1. Executive summary

The client has a solid baseline: the bearer token lives in `FlutterSecureStorage`, all live API traffic is HTTPS and additionally pinned at the Dart `dart:io` layer, Android backups are disabled, release builds use a dedicated non-debug signing key, logging is gated by `kDebugMode` and redacted, and external links are allowlisted. `flutter analyze` is clean and all **460** tests pass.

No Critical or High severity issues remain. The most important outstanding work is **server-side** and **defence-in-depth**:

| Severity | Open items | IDs |
|---|---|---|
| Critical | 0 | — |
| High | 0 | — |
| Medium | 3 | F-06 (device integrity), F-08 (change-password semantics), F-09 backend half |
| Low | 6 | F-11 (accepted/monitored), F-12, F-13, F-14, F-17, F-18 |
| Requires backend verification | 8 | B-01 … B-08 |

18 findings were reviewed in total: **6 fully closed** (F-01, F-02, F-03, F-05, F-15, F-16), **4 closed on the client with server work outstanding** (F-04, F-07, F-09, F-10), and **8 still open** (2 Medium, 6 Low). Four remediation streams were completed after the first audit cycle: log redaction (F-02/F-03), external-link allowlisting (F-10), secure storage/backup rules (F-05/F-15), and certificate pinning (F-04).

---

## 2. Scope, methodology and verification

### 2.1 Areas reviewed

- Authentication and session management: login, register, OTP, logout, delete account, change password, guest mode
- Local storage: `FlutterSecureStorage`, `SharedPreferences`, one-time token/PII migration
- API communication: Dio interceptor, endpoints, TLS/pinning, error handling, logging
- Platform integrity: Android Gradle/manifest/signing/R8, iOS project/plist/signing/ATS
- Input handling: URL launching, HTML rendering, clipboard, OTP input, payment amounts
- Notifications: FCM/APNS token handling and payload display
- Dependencies and CI: `pubspec.yaml`, `pubspec.lock`, `.github/workflows/flutter.yml`
- Payment logic: subscriptions, wallet top-up, receipts, idempotency

### 2.2 Commands and results

| Check | Result |
|---|---|
| `flutter analyze --no-fatal-infos --no-fatal-warnings` | No issues found (Flutter 3.47.1 / Dart 3.13.1) |
| `flutter test` | 460/460 tests pass |
| `git grep -n 'debugPrint(' -- '*.dart'` | 3 matches, all inside `lib/core/extensions/log.dart` behind `kDebugMode` |
| `git grep -n 'PrettyDioLogger|pretty_dio_logger'` | Only a removal comment; dependency absent from `pubspec.yaml`/lockfile |
| `keytool -list -v -keystore android/app/by3ly-keystore.jks` (password from git-ignored `android/key.properties`, not reproduced) | 1 entry, alias `by3ly`, `PrivateKeyEntry`; not `androiddebugkey`. Store type JKS. |
| `git check-ignore -v android/key.properties android/app/by3ly-keystore.jks` | Both ignored (`android/.gitignore`), neither committed |
| `AndroidManifest.xml` review | `allowBackup=false`, `networkSecurityConfig`, `fullBackupContent`, `dataExtractionRules`, `usesCleartextTraffic=false`; only `MainActivity` exported; permissions: `INTERNET`, `POST_NOTIFICATIONS` |
| `network_security_config.xml` review | `cleartextTrafficPermitted=false`, exact-host `domain-config` with two SPKI pins |
| `lib/core/security/` review | Dart-layer pinned `SecurityContext`, pin rotation manager, `pinned_certificates.dart` |
| `CacheHelper` / `SecureCache` review | Sensitive keys routed to `FlutterSecureStorage`; plaintext copies deleted by migration |
| Repo scan | No WebView, no private API keys, no committed keystore, no root/jailbreak/Frida/Play Integrity implementation, no custom deep-link intent filters |

### 2.3 Limitations

- **No backend source in this repository.** Token expiry/revocation, OTP generation and rate limiting, payment confirmation, idempotency storage and server-side authorization cannot be verified here (§4).
- No built APK/IPA was available; MobSF/apktool/class-dump and on-device proxy/backup/signing checks were not performed.
- `dart pub audit` is not available in this SDK; no offline advisory database lookup was possible. Dependency versions are compared with `dart pub outdated` only.

---

## 3. Findings

### F-01 — Release build was signed with the debug keystore
**Severity: High (original) → Closed** · **Integrity / reverse engineering**

- **Evidence:** `android/app/build.gradle.kts` loads `android/key.properties` into `signingConfigs.release`, and `buildTypes.release.signingConfig` points to it. Keystore alias is `by3ly`; both keystore and properties file are git-ignored.
- **Risk addressed:** a debug-signed APK would carry the publicly reproducible `androiddebugkey` identity, allowing a tampered APK to appear genuine and breaking update authenticity.
- **Residual:** rotate the keystore password to a strong value, back the JKS up securely, consider PKCS#12, and coordinate a key upgrade with the store if a debug-signed build was ever distributed. The password in `key.properties` is plaintext on the build machine; keep it out of VCS/CI logs.

### F-02 — Unguarded `debugPrint` in release builds
**Severity: Medium (original) → Closed** · **Logging**

- **Evidence:** all direct calls were replaced with `logError`/`logWarning`/`logSuccess` from `lib/core/extensions/log.dart`; those helpers call `debugPrint` only inside `if (kDebugMode)`. Only 3 matches remain, all in that helper file.
- **Evidence:** `.github/workflows/flutter.yml` contains a CI grep gate that fails any direct `debugPrint(` outside that file.
- **Residual:** none for release builds; see F-03 for debug-build content.

### F-03 — Tokens, passwords, OTP and PII in debug logs
**Severity: Low (downgraded from Medium) → Closed** · **Sensitive data exposure**

- **Evidence:** `lib/core/utils/log_redactor.dart` provides `redact`, `redactMap`, `redactString`, `maskSecret`, `safeUrl`. The Dio interceptor in `api_service.dart` logs method, query-free endpoint, redacted headers/data/query and status code only; response bodies and `PrettyDioLogger` were removed. `SimpleBlocObserver` logs runtime types only. Startup, FCM/APNS and chat logs are masked or metadata-only.
- **Evidence:** 8 unit tests in `test/core/log_redactor_test.dart`; stray `debugPrint(CacheTokenManger.userToken)` removed from stale Dart files under `android/app/src/main/res/profile/`.
- **Residual:** none identified in source. Debug/profile builds still print redacted metadata by design.

### F-04 — No certificate pinning / Android network security configuration
**Severity: Medium (original) → Closed on client** · **API communication**

- **Evidence:** `lib/core/security/certificate_pinning_io.dart` builds a Dio `HttpClient` from a `SecurityContext(withTrustedRoots: false)` trusting two bundled CA anchors; normal chain/hostname/expiry validation stays enabled. `pin_rotation_manager.dart` validates a versioned remote manifest (`GET /api/security/pins`) with expiry/rollback checks; 9 unit tests cover it.
- **Evidence:** `network_security_config.xml` sets `cleartextTrafficPermitted=false` and a two-pin SPKI set for the API host; referenced from the manifest together with `usesCleartextTraffic=false`.
- **Residual (server/deployment):** publish the pin-manifest endpoint and run the on-device proxy/expiry/cleartext checks in §7.

### F-05 — Android backup could expose SharedPreferences
**Severity: Medium (original) → Closed** · **Local storage / Android**

- **Evidence:** manifest sets `allowBackup=false` plus `fullBackupContent`/`dataExtractionRules` that exclude app-data domains; `SecureCache` holds sensitive keys in `FlutterSecureStorage` and migration removes legacy plaintext copies. Covered by unit tests.
- **Residual:** on-device backup/restore verification remains in §7.

### F-06 — No root/jailbreak, debugger or runtime-tampering detection
**Severity: Medium → OPEN** · **Application integrity**

- **Evidence:** no implementation found in `lib/`, `android/` or `ios/` for root/jailbreak, Frida/hooking, debugger detection, Play Integrity, App Attest or DeviceCheck.
- **Risk:** on a compromised device an attacker can read secure-storage keys, hook auth methods, or install a malicious CA. Client controls here are defence-in-depth only and must not replace backend authorization.
- **Action:** add root/jailbreak detection as telemetry (and step-up auth for high-risk flows), integrate Play Integrity/App Attest with backend-verified tokens, and mask sensitive screens in the app switcher.

### F-07 — Logout was not fail-safe; session cleanup was incomplete
**Severity: Medium (original) → Closed on client** · **Session management**

- **Evidence:** `ProfileCubit.logout()` clears local state on both success and failure paths before emitting a terminal state; `_clearSession()` awaits `SecureStorageService.deleteAllData()` and `CacheHelper.clearUserData()` and removes all auth flags. `logout_dialog.dart` navigates to login on `LogoutSuccessState` and `LogoutErrorState`; an offline-logout widget test exists.
- **Residual (server):** no client endpoint for FCM unregistration, and server-side token revocation is unverified (B-02).

### F-08 — Change password reuses the access token as `reset_token`
**Severity: Medium → OPEN** · **Authentication**

- **Evidence:** `lib/features/changePassword/data/repos/change_password_repo_imple.dart` still sends `reset_token: CacheTokenManger.userToken`; the collected old password is not used for server verification. `change_password_button.dart` calls a non-async `clearUserData()` that removes only the in-memory token and `email` and is not awaited.
- **Risk:** if the backend treats `reset_token` as a standalone capability, anyone holding the access token can change the password without the current one; other sessions may remain valid.
- **Action:** confirm backend semantics; prefer server-verified current password or a dedicated short-lived single-use reset token; never duplicate the bearer token into a body field; revoke other sessions server-side; await and complete local cleanup.

### F-09 — Top-up amount validation accepted zero/negative values
**Severity: Medium (original) → Closed on client; server enforcement OPEN** · **Payment logic**

- **Evidence:** `lib/features/PaymentBalance/data/validators/top_up_amount.dart` rejects empty, negative, zero, sub-1.00, over-100000.00, malformed and non-finite amounts, allows at most 2 decimals and normalizes to a 2-decimal wire string. `WalletCubit` blocks concurrent submits and reuses a random 32-hex idempotency key for retries; `WalletRepoImpl` sends both `Idempotency-Key` header and `idempotency_key` field and re-validates.
- **Residual (server, B-07):** the contract in `docs/wallet_top_up_server_contract.md` (bounds, decimal handling, `UNIQUE(user_id, idempotency_key)`, row lock/transaction, webhook-confirmed crediting, rate limiting) has not been verified.

### F-10 — External links opened without an allowlist
**Severity: Low → Closed on client** · **URL handling**

- **Evidence:** `lib/core/utils/external_link_guard.dart` allows only `https://` with an exact allowlisted host (the `EndPoints.baseUrl` host and `by3li.com`), rejecting user-info, non-443 ports, whitespace and unknown/lookalike hosts. It is used by `BannerLink`/`home_banner_slider.dart` and by legal-HTML `onLinkTap`. `mailto:`/`tel:` targets are restricted to app-owned constants in `HelpSupportCubit`, and `AddBalanceCubit` rejects non-configured phone numbers.
- **Evidence:** 5 guard tests plus updated banner tests; policy in `docs/external_links_allowlist.md`.
- **Residual (server):** backend must store only vetted banner/HTML links and sanitize HTML; restrict chat image hosts server-side.

### F-11 — Clipboard usage
**Severity: Low → Accepted / monitored** · **Privacy**

- **Evidence:** clipboard writes are limited to payment account numbers, phone numbers, support email and chat message text (`transfer_method_card.dart`, `phone_numbers_dialog.dart`, `instapay_sheet.dart`, `chat_view.dart`, `help_support_view_body.dart`). No token, password or OTP is copied.
- **Action:** none required; do not add sensitive values to the clipboard in future.

### F-12 — OTP input not validated client-side
**Severity: Low → OPEN** · **Input validation**

- **Evidence:** `pin_code_text_field_widget.dart` has no `validator`; `beforeTextPaste: (_) => true` accepts any pasted text. Blank/partial OTP can be submitted.
- **Action:** require exactly 6 digits and reject non-numeric paste; server-side rate limiting remains mandatory (B-03).

### F-13 — Firebase/Shorebird public configuration in source
**Severity: Low → OPEN (configuration review)** · **Secrets**

- **Evidence:** `lib/firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist`, `shorebird.yaml`, `firebase.json` contain Firebase **public** API keys/project IDs and a Shorebird `app_id`. No private keys or OAuth client secrets were found (`oauth_client` empty).
- **Action:** enforce Firebase API-key restrictions and correct Firestore/Storage rules (no Firestore usage observed); do not reproduce key values in docs.

### F-14 — iOS release signing identity appears to be development
**Severity: Low → OPEN** · **iOS integrity**

- **Evidence:** `ios/Runner.xcodeproj/project.pbxproj` sets `"CODE_SIGN_IDENTITY[sdk=iphoneos*]" = "iPhone Developer"` at project level and `CODE_SIGN_STYLE = Automatic`; no release override was found in the xcconfigs.
- **Action:** inspect an actual release archive with `codesign -dvvv`; set `CODE_SIGN_IDENTITY = "Apple Distribution"` and a production profile for Release/Profile, or verify that the export options plist reliably overrides it.

### F-15 — FCM token and email stored unencrypted in SharedPreferences
**Severity: Medium (original) → Closed** · **Local storage**

- **Evidence:** `CacheHelper` routes `email`, `fcmToken`, `fcmTokenSynced`, `isGuest`, `isActive`, `requiresOtp` and legacy PII keys to `SecureCache` → `FlutterSecureStorage`; only non-sensitive preferences remain in `SharedPreferences`. Startup migration deletes plaintext copies.
- **Residual:** values are now redacted in logs (F-03); memory extraction on a compromised device remains a device-integrity concern (F-06).

### F-16 — Missing Android manifest hardening flags
**Severity: Low → Closed (superseded)** · **Android configuration**

- **Evidence:** the manifest now declares `networkSecurityConfig`, `allowBackup=false`, `fullBackupContent`, `dataExtractionRules` and `usesCleartextTraffic=false`; only `MainActivity` is exported; permission set is minimal.
- **Action:** none. Keep exported components at the current minimum.

### F-17 — Outdated dependencies
**Severity: Low → OPEN** · **Supply chain**

- **Evidence:** `dart pub outdated` reports, among others, `firebase_core 4.15.0→5.2.0`, `firebase_messaging 16.7.0→17.1.0`, `firebase_crashlytics 5.4.0→6.1.0`, `flutter_bloc 8.1.6→9.1.2`, `flutter_local_notifications 20.1.0→23.0.4`, `cached_network_image 3.4.1→4.0.7`, `image_picker 1.2.3→1.2.4`, `url_launcher 6.3.2→6.3.3`; `html 0.15.6` is pinned via `dependency_overrides`. No critical CVE was confirmed statically.
- **Action:** upgrade in staged branches with regression tests, remove the `html` override by upgrading `flutter_html`, and enable automated dependency advisories.

### F-18 — Inconsistent multipart filename normalization
**Severity: Low → OPEN (partially fixed)** · **Robustness**

- **Evidence:** `chat_repository_impl.dart` and `support_chat_repository_impl.dart` split on `RegExp(r'[\\/]')`, but `packages_repos_imple.dart`, `wallet_repos_imple.dart`, `add_advertisements_repos_imple.dart` and `update_profile_data_cubit.dart` still use `split('/')`, which fails on Windows-style paths.
- **Action:** use `path.basename()` everywhere and generate a server-safe filename; low security impact.

---

## 4. Backend verification required

These items cannot be settled from the Flutter source and are **not** counted as confirmed client vulnerabilities.

| ID | Area | What must be verified server-side | Client evidence |
|---|---|---|---|
| B-01 | Guest-mode authorization | Every action gated by `GuestGuard` must be enforced on the Bearer token server-side; the guard is UX only. | `lib/core/utils/guest_guard.dart` and call sites |
| B-02 | Token expiry/revocation | Expiry, revocation/denylist and logout invalidation; no refresh flow exists in the client and any 401 logs out. | `api_service.dart`, `end_points.dart`, `storage_keys.dart` |
| B-03 | OTP generation/verification | Server-generated, random ≥6 digits, single-use, short-lived, rate-limited and locked out after attempts. Client accepts blank/partial OTP (F-12). | `pin_code_text_field_widget.dart`, `otp_button.dart` |
| B-04 | Payment/order truth | Checkout, top-up, receipts and subscription activation validated server-side; client receives only final status; no client-trusted price is sent. | `packages_repos_imple.dart`, `transfer_view.dart` |
| B-05 | Push payload sensitivity | FCM `data` is displayed verbatim; server must not put PII, OTPs, balances or payment details in push payloads. | `notification_service.dart` |
| B-06 | Payments feature flag | `ProfileCubit.paymentsEnabled` defaults to `true` before profile load; server must independently enforce availability. | `profile_cubit.dart`, `transfer_view.dart` |
| B-07 | Wallet top-up controls | Implement `docs/wallet_top_up_server_contract.md`: bounds, decimals, valid method/receipt, `UNIQUE(user_id, idempotency_key)`, transaction + row lock, webhook-confirmed crediting, rate limiting. | `top_up_amount.dart`, `wallet_cubit.dart`, `wallet_repos_imple.dart` |
| B-08 | External content vetting | Only vetted banner links and sanitized HTML; restrict chat image hosts; the client allowlist (F-10) is defence-in-depth only. | `external_link_guard.dart`, `docs/external_links_allowlist.md` |

---

## 5. Controls confirmed

| ID | Observation |
|---|---|
| O-01 | Bearer token in `FlutterSecureStorage` with one-time migration from plaintext `SharedPreferences`; first-run cleanup wipes secure storage and user data. |
| O-02 | HTTPS only; no certificate validation is disabled; Dart-layer CA pinning + Android NSC; no ATS exceptions on iOS. |
| O-03 | Android R8 minification/resource shrinking enabled; iOS Release uses optimization and whole-module compilation. |
| O-04 | No WebView or JS bridge — `flutter_html` renders static legal HTML only; external links are allowlisted. |
| O-05 | Static analysis clean, minimal Android permissions, no committed keystore, no private API keys, CI guard against direct logging. |

---

## 6. Remediation roadmap (open work only)

| Priority | Action | Findings | Effort |
|---|---|---|---|
| P1 | Implement Play Integrity/App Attest and root/jailbreak signals (backend-verified) | F-06 | High |
| P1 | Fix change-password semantics: current password or dedicated reset token, revoke sessions, await cleanup | F-08 | Medium |
| P1 | Enforce wallet top-up contract and idempotency server-side | F-09, B-07 | Medium |
| P2 | Verify B-01…B-08 with backend owners | §4 | Medium |
| P2 | Add OTP client validation (exactly 6 digits, numeric paste only) | F-12, B-03 | Low |
| P2 | Deploy pin-manifest endpoint; perform device-level pin/proxy/backups checks | F-04, F-05 | Medium |
| P3 | Confirm iOS distribution signing on a real archive | F-14 | Low |
| P3 | Upgrade dependencies, remove `html` override, enable automated advisories | F-17 | Medium |
| P3 | Normalize multipart filenames with `path.basename()` | F-18 | Low |
| P3 | Enforce Firebase key restrictions and storage rules | F-13 | Low |

---

## 7. Retest plan

Completed locally on 2026-11-30:

| # | Finding | Check | Result |
|---|---|---|---|
| 1 | F-02/F-03 | `git grep "debugPrint("` + CI guard + redaction unit tests | ✅ 3 gated matches; 8 redaction tests pass |
| 2 | F-09 | Validator/idempotency unit tests | ✅ Client behavior covered |
| 3 | F-10 | Allowlist unit tests and updated banner tests | ✅ Allow/deny cases covered |
| 4 | Regression | `flutter analyze`, `flutter test` | ✅ Clean; 460/460 pass |

Still to execute (device or backend dependent):

| # | Finding | Check |
|---|---|---|
| 5 | F-01 | Build a release APK; `apksigner verify --print-certs` must not show `androiddebugkey` |
| 6 | F-04 | Proxy with a user-installed CA must fail; plain HTTP must be blocked; backup/expiry pin rotation must work |
| 7 | F-05 | Take a local/cloud backup of a release build and confirm no app data is restored |
| 8 | F-07 | Force offline logout; confirm local data is wiped and backend revokes the token + unregisters FCM |
| 9 | F-08 | Change password with a wrong old password; confirm server rejection and invalidation of other sessions |
| 10 | F-12/B-03 | Submit blank/partial OTP; confirm client rejection and server lockout |
| 11 | F-14 | `codesign -dvvv` on a release IPA; confirm Apple Distribution signing |
| 12 | F-10 | Tap disallowed/allowed links on a device and confirm the guard's behavior in the browser |

---

## 8. Closing notes

- Authentication, session validity, OTP verification, payment amounts/status, subscription activation and order status **must** be enforced by the backend; client checks in this app are UX/defence-in-depth only.
- TLS validation must remain enabled. The pinning work in F-04 adds validation; it does not weaken it.
- F-09's client validation and idempotency key, F-07's local logout cleanup and F-10's URL allowlist are not substitutes for server-side enforcement.
- Keep release signing material out of version control, rotate the keystore password, and back up the keystore securely.
