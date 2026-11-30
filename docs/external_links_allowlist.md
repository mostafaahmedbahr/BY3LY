# External link allowlist (F-10)

All user-tappable web links are server-influenced content (home banners and
`<a href>` inside the About/Terms/Privacy HTML). They are gated by a single
client-side allowlist: `lib/core/utils/external_link_guard.dart`.

## Policy

A link is launched in the external browser **only** when all of these hold:

- scheme is `https` (plain `http`, `javascript:`, `tel:`, `mailto:`, `file:`,
  `data:` are rejected for web links);
- host is an exact, case-insensitive match of an entry in
  `ExternalLinkGuard.allowedHosts` — no wildcards, no subdomains;
- no user-info component (`https://trusted.com@evil.test/` is rejected);
- no non-default port;
- no embedded whitespace/newlines.

Bare hosts and protocol-relative URLs (`//host/path`) are normalized to
`https://` **before** the host check, so they cannot bypass the allowlist.

## Current allowlist

| Host | Reason |
|---|---|
| host of `EndPoints.baseUrl` (`by3li.axeviadigital.com`) | app's own backend, derived automatically so it cannot drift |
| `by3li.com` | official brand domain (matches the support email domain) |

## Adding a domain

1. Confirm the domain is owned by the product and required by a shipped flow.
2. Add the exact host (lowercase, no scheme, no port, no wildcard) to
   `ExternalLinkGuard.allowedHosts`.
3. Add a positive and a negative case to
   `test/core/external_link_guard_test.dart`.
4. Document the business reason in the table above.

Do not add broad suffixes (e.g. `.com`) or user-generated domains.

## Other URL sinks

- `mailto:` and `tel:` actions are built from app-owned constants only
  (`HelpSupportConfig`, `AddBalanceConfig`) and are validated before launch;
  they never accept server or user input.
- Remote chat/support images are loaded by `CachedNetworkImage` from API
  responses. They are not opened as links. Keep image hosts restricted to the
  API host on the backend; client-side redaction of their URLs is covered by
  `lib/core/utils/log_redactor.dart`.

## Client-side limitation

This is defence-in-depth, not an authorization control. The backend must still
store only vetted banner/HTML links and sanitize HTML content; a compromised
backend can always serve allowlisted-but-malicious paths.
