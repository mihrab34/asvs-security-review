---
name: asvs-security-review
description: Security review of a completed feature, bug fix or code change against OWASP ASVS 5.0.0. Use before marking any feature, bug or fix as done, when asked for a security review/audit of recent changes, or when a sub-agent is asked to gate a change on security. Produces a findings report with ASVS requirement IDs and a PASS/FAIL verdict.
---

# ASVS Security Review

Review a code change against the OWASP Application Security Verification Standard (ASVS) **v5.0.0** and report concrete, evidence-backed findings. This skill is a **gate**: it runs after implementation and before the work is declared complete.

- Project site and downloads (PDF, Word, CSV): https://asvs.owasp.org/
- Standard: https://github.com/OWASP/ASVS (stable: 5.0.0, May 2025; the repo also holds JSON and other formats)
- Authoritative requirement text (CSV, pinned): https://github.com/OWASP/ASVS/raw/v5.0.0/5.0/docs_en/OWASP_Application_Security_Verification_Standard_5.0.0_en.csv
- Chapter sources: `5.0/en/` in the repo (e.g. `0x10-V1-Encoding-Sanitization.md` ... `0x26-V17-WebRTC.md`)
- Cheat sheet index mapped to ASVS sections: https://cheatsheetseries.owasp.org/IndexASVS.html

ASVS is licensed CC BY-SA 4.0. Cite requirement IDs; do not paste large blocks of the standard into reports.

## Ground rules

1. **Review, don't rewrite.** Default to read-only. Report findings and proposed fixes. Only edit code if the caller explicitly asks you to fix.
2. **Evidence or it didn't happen.** Every finding cites `file:line` and a short description of the code path. No speculative findings; if you can't confirm, mark it "Needs verification" and say what to check.
3. **Review the change, in context.** Start from the diff, but follow data flows outward (callers, middleware, config) when a control might live elsewhere. Don't audit the whole repo unless asked.
4. **Cite IDs in versioned form**: `v5.0.0-1.2.5`. IDs change between versions, so never use bare IDs. Look up exact IDs and wording in the CSV; if you can't fetch it, cite the chapter and section (e.g. `v5.0.0 V8.2`) and say the ID is unverified.
5. **Mark non-applicable chapters N/A with a one-line reason.** Silence is not a pass.
6. **Never print secrets** found in code or config. Reference the location and the type of secret only.

## Step 1: Scope the change

Determine what changed:

```
git status --short
git diff --stat <base>...HEAD     # or: git diff --stat (uncommitted)
git diff <base>...HEAD
```

If the caller named files, a PR, or a feature description, use that. Write a 3-5 line summary: what the feature does, what data it touches, who can call it (anonymous / authenticated / admin / internal service), and which trust boundaries it crosses (browser, API, DB, third party, file system, queue).

## Step 2: Choose the level

ASVS has three levels. Level 1 is the baseline for every application, Level 2 is the comprehensive standard-practice level, and Level 3 covers high-assurance systems.

- **Default: L2** for anything handling user accounts, personal data, money, or admin functions.
- **L1** only for low-risk, public, non-sensitive apps.
- **L3** for high-value systems (payments core, health, critical infrastructure) or when the caller requests it.

If the project states a target level (README, `SECURITY.md`, CLAUDE.md), use that. Otherwise state the level you assumed in the report.

## Step 3: Map the change to chapters

Select chapters from what the diff actually does. Always run the **Always-on** set.

| ASVS 5.0 chapter | Trigger in the change |
|---|---|
| V1 Encoding and Sanitization | **Always-on.** Any output to HTML/JS/SQL/shell/LDAP/XML/templates, deserialization, dynamic queries |
| V2 Validation and Business Logic | **Always-on.** New inputs, workflows, limits, state transitions, anything with money/quotas/inventory |
| V3 Web Frontend Security | HTML/JS/CSS, cookies, CSP/headers, `postMessage`, redirects, third-party scripts |
| V4 API and Web Service | New or changed endpoints, GraphQL, WebSockets, webhooks |
| V5 File Handling | Uploads, downloads, file paths, archives, image/doc processing |
| V6 Authentication | Login, signup, password/MFA/reset flows, API keys, service credentials |
| V7 Session Management | Session creation/expiry/logout, cookies, "remember me", device sessions |
| V8 Authorization | **Always-on.** Any access to data or actions by a user/role/tenant |
| V9 Self-contained Tokens | JWT/PASETO/signed tokens |
| V10 OAuth and OIDC | OAuth/OIDC client, authorization server, resource server, SSO |
| V11 Cryptography | Hashing, encryption, signing, random values, key handling |
| V12 Secure Communication | TLS config, outbound HTTP/service-to-service calls, cert validation |
| V13 Configuration | Env/config changes, secrets, feature flags, new dependencies/services, build/deploy files |
| V14 Data Protection | PII/sensitive data stored, cached, logged, exported or sent to third parties |
| V15 Secure Coding and Architecture | **Always-on.** New dependencies, concurrency, unsafe/unmanaged code, trust boundaries |
| V16 Security Logging and Error Handling | **Always-on.** New security-relevant events, error paths, log content |
| V17 WebRTC | TURN/STUN, media, signaling |

Always-on set: **V1, V2, V8, V15, V16**.

## Step 4: Review checklist (what to look for)

These are review prompts paraphrased from the standard's intent, not a replacement for it. For the final report, confirm exact IDs in the CSV.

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

## Step 5: Tooling (use what's available; don't block on it)

If the repo already has these, run them against the changed files and fold results in. Do not install heavy tooling just for this review.

- Secrets: `gitleaks`, `trufflehog`
- SAST: `semgrep` (`--config auto`), language linters with security rules (`bandit`, `gosec`, `eslint-plugin-security`)
- Dependencies: `npm audit`, `pip-audit`, `osv-scanner`, `cargo audit`
- Tests: run the project's existing test suite if the change touches security logic

Tool output is a lead, not a finding. Confirm in the code before reporting.

## Step 6: Report

Use exactly this structure.

```
# Security Review: <feature / PR / fix>
ASVS version: 5.0.0 | Target level: L<1|2|3> (<assumed|stated by project>)
Scope: <files/commits reviewed>
Summary: <2-3 lines: what the change does, overall risk>

## Verdict: PASS | PASS WITH NOTES | FAIL
<one-line reason>

## Findings
### [SEV] <short title>
- ASVS: v5.0.0-<id> (<level>)  <- one or more
- Location: path/to/file.ext:LINE
- Evidence: <what the code does, concisely>
- Impact: <what an attacker can do>
- Fix: <specific change>
- Confidence: Confirmed | Needs verification (<what to check>)

## Chapters reviewed
| Chapter | Result | Note |
|---|---|---|
| V1 | Pass / Findings / N/A | <reason if N/A> |
...

## Not verified / assumptions
<anything you couldn't check: missing config, runtime behavior, external services>
```

**Severity**
- **CRITICAL**: remote exploitation or full auth/authz bypass, injection, secret exposure, mass data exposure. Always FAIL.
- **HIGH**: exploitable with some conditions (IDOR, stored XSS, weak token validation, missing CSRF on sensitive action). FAIL.
- **MEDIUM**: weakens defense in depth or exploitable only in unlikely conditions. PASS WITH NOTES if no higher findings; must be tracked.
- **LOW / INFO**: hardening, missing logging detail, documentation gaps.

**Verdict rule**: any CRITICAL or HIGH finding means **FAIL**. The work is not complete until those are fixed and the review is re-run on the fix.

## Using this skill as a gate

**Directly:** ask Claude, "Run the asvs-security-review skill on the changes in this branch."

**From a sub-agent (recommended):** a fresh agent reviews without the author's blind spots. When finishing a feature, bug or fix, launch a reviewer sub-agent with a prompt like:

> Use the asvs-security-review skill. Review the changes in `git diff main...HEAD` (feature: <one-line description>). Target level L2. Read-only: do not edit files. Return the report in the skill's format, with a verdict.

Then act on the result:
1. FAIL: fix CRITICAL/HIGH findings, then re-run the review on the new diff.
2. PASS WITH NOTES: fix or explicitly record the MEDIUM items (issue/TODO with ASVS ID).
3. PASS: proceed to mark the task complete.

**Make it automatic:** add to the project's `CLAUDE.md`:

```
Before marking any feature, bug fix or refactor complete, spawn a sub-agent that runs the
asvs-security-review skill on the diff. Do not report the task done until the verdict is PASS
or PASS WITH NOTES, and include the verdict in your final summary.
```

## Limits of this review

- This is a code-level review against ASVS requirements. It does not replace a penetration test, threat model, or dependency/infrastructure audit.
- Runtime, deployment and third-party behavior can't be confirmed from the diff alone. List these under "Not verified".
- ASVS requirement IDs and text come from v5.0.0. If the project moves to a newer ASVS release, update the pinned version and CSV link at the top of this file.
