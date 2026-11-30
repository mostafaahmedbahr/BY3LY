# Certificate pinning (F-04)

> ملخص عربي: التطبيق كان يستخدم HTTPS بالفعل، لكنه كان يثق في أي هيئة شهادات
> مثبتة على الجهاز. بعد هذا التغيير، اتصالات Dio لا تثق إلا بشهادات CA محمولة
> داخل التطبيق (أساسية + احتياطية). التحقق الطبيعي من TLS لم يتعطل؛ تمت إضافة
> طبقة تقييد فقط. الشهادات قابلة للتدوير عن بُعد دون تعطيل التطبيق، وتوجد
> اختبارات للانتهاء والتدوير.

## 1. What protects what

| Layer | Mechanism | Covers |
|---|---|---|
| Flutter / Dio (real API traffic) | `lib/core/security/certificate_pinning_io.dart` builds an `HttpClient` with `SecurityContext(withTrustedRoots: false)` and adds only the pinned CA certificates as trust anchors | Login, payments, chat, all API calls made through `ApiService` |
| Android native stack | `android/app/src/main/res/xml/network_security_config.xml` (`cleartextTrafficPermitted=false` + `pin-set` with primary and backup SPKI hashes) | Plugin/native network calls, explicit cleartext denial |
| Remote rotation | `lib/core/security/pin_rotation_manager.dart` fetches/validates/caches a pin manifest from `GET /api/security/pins` | Adding new anchors without an app release |

**Important Flutter detail:** `dart:io`'s `HttpClient` runs TLS through the
Flutter engine's BoringSSL, **not** Android's `HttpURLConnection`/OkHttp stack.
A `network_security_config.xml` pin-set is therefore *not* applied to Flutter's
own HTTP traffic. The Dart-layer anchors are the control that actually closes
F-04; the XML is defence in depth for native components.

Normal TLS validation (chain, hostname, expiry) is still performed by
BoringSSL. We do **not** use `badCertificateCallback` returning `true`, and we
do not disable verification.

## 2. Bundled anchors (verified live 2026-11-30)

Host: `by3li.axeviadigital.com` (TLS 1.3, certificate issued 2026-11-21).

| Role | Certificate | Valid until | SHA-256(SPKI) base64 |
|---|---|---|---|
| Primary anchor | Let's Encrypt `YE1` intermediate | 2028-09-02 | `brzvtCELCIZUo4sD/qPX0ccRtPsd3DY6RfmxpOU9oB4=` |
| Backup anchor | ISRG `Root YE` (cross-signed) | 2032-09-02 | `sCkq5UWXjg+7mKu9lMhhYF5bGLsy7VI/UNW3tccdR7w=` |
| Leaf (for Android pin-set) | `CN=by3li.axeviadigital.com` | 2027-02-19 | `9MK6yh94LZq0WmmaYC7ECnje2vhhRbAF/UYfaVms88A=` |

Both anchors were tested as the sole trust anchor against the live endpoint and
accepted the connection. An empty trust store was tested and rejected the
handshake (`HandshakeException`), confirming that user-installed CAs are
ignored.

DER bytes of the anchors live in `lib/core/security/pinned_certificates.dart`.
The leaf/intermediate SPKI values are also asserted by unit tests, so an
accidental edit to the constants fails CI.

## 3. Rotation

### 3.1 Normal renewal (leaf certificate)

Let's Encrypt rotates the leaf every ~90 days. Because the **intermediate CA
key does not change**, the app keeps trusting the new leaf automatically - no
pin update and no app release are needed. This is why we pin anchors rather
than only the leaf certificate.

### 3.2 Changing a CA anchor without an app release

The app reads a manifest from `GET https://by3li.axeviadigital.com/api/security/pins`
over the already-pinned connection. A rogue user CA cannot forge the response
because the connection itself requires a pinned anchor. Rules enforced by
`PinManifest.parse` / `canApplyPinManifest`:

```json
{
  "version": 2,
  "host": "by3li.axeviadigital.com",
  "notAfter": "2030-01-01T00:00:00Z",
  "anchors": [
    {
      "id": "letsencrypt-new-intermediate-2028",
      "derBase64": "<base64 DER of the new CA certificate>",
      "notAfter": "2031-01-01T00:00:00Z",
      "bootstrap": false
    },
    {
      "id": "letsencrypt-ye1-intermediate-2025",
      "derBase64": "<existing bundled anchor>",
      "notAfter": "2028-09-02T23:59:59Z",
      "bootstrap": true
    }
  ]
}
```

* `version` must be a strictly increasing integer (rollback protection).
* `host` must equal the live API host.
* Manifest and every anchor must be unexpired at application time.
* At least one anchor must be a bundled bootstrap anchor (`bootstrap: true`),
  so a broken manifest can never remove all local trust.
* Effective anchors = bundled anchors **plus** valid manifest anchors
  (deduplicated by DER bytes); expired anchors are dropped.

The manifest is cached in `SharedPreferences` under `certificatePinManifest`,
loaded before Dio is created, and refreshed once after the first frame. It can
only **add** anchors; removing a compromised bundled anchor still requires an
app release (this is a deliberate fail-safe trade-off).

Rollout order for a CA change:

1. Deploy the new CA on the server while keeping the old chain available.
2. Publish a manifest with the new anchor **and** an existing bootstrap anchor.
3. Confirm clients have loaded `version > old` (server access-log / telemetry).
4. Only then switch the server to the new chain exclusively.
5. In a later app release, replace the bundled anchors and bump the manifest
   version again.

### 3.3 Regenerating pin values

From a machine that can reach the API:

```bash
node -e '
const tls=require("tls"),c=require("crypto");
const s=tls.connect({host:"by3li.axeviadigital.com",port:443,
  servername:"by3li.axeviadigital.com"},()=>{
  let x=s.getPeerCertificate(true);
  while(x&&x.raw){const k=x.raw.toString("base64").replace(/(.{64})/g,"$1\n");
    console.log(x.subject, c.createHash("sha256").update(x.raw).digest("base64"));
    x=x.issuerCertificate;}
  s.end();});'
```

`openssl s_client -showcerts -connect by3li.axeviadigital.com:443 -servername
by3li.axeviadigital.com` followed by `openssl x509 -pubkey -noout | openssl pkey
-pubin -outform DER | openssl dgst -sha256 -binary | base64` gives the same SPKI
hash for each certificate in the chain.

Regenerate the Android `pin-set` whenever the leaf **key** changes, and update
`CertificatePins.leafSpkiSha256Base64` + the unit test fixture together.
Update the bundled DER anchors only when a CA key changes.

## 4. Expiry / rotation tests

`flutter test test/core/certificate_pinning_test.dart` covers:

* SPKI extraction and hash of the real leaf/intermediate certificates.
* Expired anchor and expired manifest rejection.
* Manifest rollback, wrong host, malformed JSON/base64, missing bootstrap.
* Effective anchors after rotation include both bundled and new anchors.
* Pinning adapter creation succeeds with anchors and fails closed with none.

Device/integration checks still required before release:

1. With a proxy that installs a user CA (e.g. mitmproxy/Fluxzy), confirm login
   fails with a TLS/pin error rather than succeeding.
2. Confirm plain `http://by3li.axeviadigital.com` is blocked (NSC +
   `usesCleartextTraffic=false`).
3. Point the API at a test server using the **backup** anchor only; confirm the
   app still connects when the primary anchor certificate has expired.
4. Deploy a manifest with a new anchor; confirm `certificatePinManifest` is
   written and a subsequent restart uses it.

## 5. Limitations

* Only traffic created through the pinned `Dio` instance is protected.
  `CachedNetworkImage`, Firebase/FCM and `url_launcher` use their own network
  stacks and keep normal OS trust. Proxying remote images is a separate F-10
  improvement.
* A fully compromised backend can serve a malicious pin manifest; the
  bootstrap requirement limits accidental lockout but is not a signature.
  Signing the manifest with an on-device public key is a future hardening step.
* Root/jailbreak tooling can patch the app binary and remove pinning; this is
  covered by F-06 (Play Integrity / App Attest), not by pinning alone.
* Android NSC pins have no `expiration` attribute on purpose: after the pinned
  key expires the app should fail closed rather than silently fall back to
  ordinary CA trust.
