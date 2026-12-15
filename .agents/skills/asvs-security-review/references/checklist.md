# ASVS 5.0.0 review checklist

Review prompts paraphrased from the intent of each ASVS chapter. They are a guide to what to
look for, not a replacement for the standard. Confirm exact requirement IDs and wording in the
pinned CSV before putting an ID in a report:
https://github.com/OWASP/ASVS/raw/v5.0.0/5.0/docs_en/OWASP_Application_Security_Verification_Standard_5.0.0_en.csv

Only read the chapters selected in Step 3 of `SKILL.md` (plus the always-on set).

**V1 Encoding and Sanitization**
- Output is encoded for its context (HTML body vs attribute vs JS vs URL vs CSS); no raw string-built markup.
- SQL/NoSQL/ORM queries are parameterized; no string concatenation with user input, including `ORDER BY`/column names.
- OS commands avoid shell interpolation; arguments are passed as arrays, or inputs are strictly allow-listed. (`v5.0.0-1.2.5` covers OS command injection.)
- LDAP/XPath/template/header/log injection considered where used.
- No unsafe deserialization of untrusted data (pickle, Java native, YAML `load`, etc.); XML parsers have external entities disabled.
- Untrusted data used for outbound requests is checked against an allow-list (SSRF).

**V2 Validation and Business Logic**
- Server-side validation of type, length, range and format against an expectation, not only client-side.
- Business rules enforced server-side: limits, quotas, sequence of steps, idempotency, race conditions / double-submit on state-changing or money-moving actions.
- Mass-assignment/over-posting blocked (explicit allow-list of bindable fields).
- Rate limiting / anti-automation on expensive or abusable actions.

**V3 Web Frontend Security**
- No `innerHTML`/`dangerouslySetInnerHTML`/`eval`-style sinks fed by untrusted data.
- Cookies: `Secure`, `HttpOnly`, appropriate `SameSite`, scoped path/domain.
- CSRF protection on state-changing requests that rely on cookie auth.
- Security headers/CSP present and not weakened by the change; redirects/open-redirect targets validated; third-party scripts pinned/integrity-checked.

**V4 API and Web Service**
- Every endpoint has authentication and authorization applied by default, not opt-in.
- Content-type and schema enforced; unexpected fields rejected or ignored safely.
- GraphQL: depth/complexity limits, introspection policy, per-field authorization.
- WebSockets: origin check, auth at connect and on messages.
- Webhooks verify signatures and handle replays.

**V5 File Handling**
- Size limits, extension AND content-type/magic validation, safe generated storage names (never user-supplied paths).
- Path traversal prevented on read/write/extract (zip-slip).
- Uploaded files stored outside web root / served with safe headers (`Content-Disposition`, `nosniff`), scanned where policy requires.

**V6 Authentication**
- Passwords: sensible length rules, no composition theater, breached-password check where feasible, stored with a modern password hash (argon2id/scrypt/bcrypt) with per-user salt.
- Reset/recovery flows: single-use, short-lived tokens; no user enumeration in responses/timing; no secrets in URLs that get logged.
- MFA cannot be bypassed by alternate paths; brute-force/credential-stuffing throttling in place.
- Service credentials and API keys are not hard-coded and can be rotated.

**V7 Session Management**
- New session ID on login/privilege change; high-entropy, server-validated; invalidated on logout and password change.
- Idle and absolute timeouts; session tokens never in URLs.

**V8 Authorization**
- Authorization enforced **server-side on every request**, at the function AND object level (BOLA/IDOR): the caller is checked against the specific record, not just "is logged in".
- Multi-tenant isolation: tenant/org ID derived from the session, not from request parameters.
- Least privilege by default; admin/internal functions separately protected; deny on missing rule.
- Authorization decisions use current permissions (no stale claims for sensitive actions).

**V9 Self-contained Tokens**
- Signature verified with a pinned algorithm (reject `none`/algorithm confusion); `iss`, `aud`, `exp`, `nbf` validated.
- Keys from trusted sources only; token lifetime short; revocation strategy exists for sensitive use.
- No sensitive data in unencrypted token payloads.

**V10 OAuth and OIDC**
- Authorization code flow with PKCE for public clients; no implicit flow.
- Exact redirect URI matching; `state`/nonce checked; token audience and scope validated at the resource server.
- Client secrets not shipped to browsers/mobile apps; tokens stored appropriately.

**V11 Cryptography**
- Uses vetted libraries and current algorithms; no custom crypto, ECB, MD5/SHA-1 for security, or hard-coded keys/IVs.
- Security-relevant random values come from a CSPRNG (not `Math.random`, `rand()`).
- Key management: keys separated from data, rotatable, not in source control.

**V12 Secure Communication**
- TLS for all external and internal service calls handling sensitive data; certificate validation never disabled (`verify=False`, `rejectUnauthorized: false`).
- Current TLS versions and sane cipher configuration where the change touches it.

**V13 Configuration**
- No secrets, tokens or credentials in code, logs, images or committed config; secrets come from a secret store/env.
- Debug/admin endpoints, default accounts, verbose stack traces are off in production.
- New dependencies/images: pinned versions, known-vulnerability check (`npm audit`, `pip-audit`, `osv-scanner`, etc. if available), from trusted registries.
- Least-privilege service accounts and network exposure for new components.

**V14 Data Protection**
- Sensitive data is identified and minimized; not collected "just in case".
- Not exposed in URLs/query strings, client-side storage, caches, or third-party calls; response caching headers set for sensitive responses.
- Encrypted at rest where policy requires; retention/deletion path exists.
- API responses return only fields the caller needs (no whole-object serialization leaks such as password hashes or internal IDs).

**V15 Secure Coding and Architecture**
- Dependencies justified and maintained; no use of known-vulnerable versions.
- Trust boundaries explicit: data from outside a boundary is treated as untrusted.
- Thread-safety/race conditions on security decisions (TOCTOU); resource exhaustion (unbounded loops, regex DoS, unbounded memory/allocation).
- Memory-unsafe or unmanaged code reviewed for bounds/lifetime issues.
- Key security decisions are documented (ASVS 5.0 emphasizes documented security decisions).

**V16 Security Logging and Error Handling**
- Security-relevant events logged (auth success/failure, access-control failures, input-validation failures on sensitive paths, admin actions) with who/what/when/where.
- Logs contain no secrets, tokens, passwords, full card numbers or unnecessary PII; log injection prevented (newlines/control chars).
- Errors fail closed; generic message to the client, detail only in server logs; no stack traces or internals in responses.

**V17 WebRTC**
- TURN/STUN credentials short-lived and authenticated; signaling channel authenticated; media encrypted (DTLS-SRTP).
