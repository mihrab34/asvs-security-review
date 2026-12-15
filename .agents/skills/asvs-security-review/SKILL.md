---
name: asvs-security-review
description: Security review of a completed feature, bug fix or code change against OWASP ASVS 5.0.0. Use before marking any feature, bug fix or refactor as done, when asked for a security review or audit of recent changes, or when a reviewer agent is asked to gate a change on security. Produces a findings report with ASVS requirement IDs and a PASS / PASS WITH NOTES / FAIL verdict. Skip for pure docs, formatting or test-only changes with no behavior change.
license: MIT
---

# ASVS Security Review

Review a code change against the OWASP Application Security Verification Standard (ASVS)
**v5.0.0** and report concrete, evidence-backed findings. This is a **gate**: it runs after
implementation and before the work is declared complete.

This skill is agent-neutral. It needs only the ability to read files and run read-only `git`
commands. Everything else (scanners, tests) is optional.

References (load on demand, not up front):
- `references/checklist.md`: per-chapter review prompts (read only the chapters you selected)
- `references/report-template.md`: exact report format, severity scale and verdict rule
- Standard: https://github.com/OWASP/ASVS (stable 5.0.0, May 2025) and https://asvs.owasp.org/
- Pinned requirement CSV: https://github.com/OWASP/ASVS/raw/v5.0.0/5.0/docs_en/OWASP_Application_Security_Verification_Standard_5.0.0_en.csv

ASVS is licensed CC BY-SA 4.0. Cite requirement IDs; don't paste large blocks of the standard.

## Ground rules

1. **Review, don't rewrite.** Read-only by default. Report findings and proposed fixes; edit code
   only if the caller explicitly asks you to fix.
2. **Evidence or it didn't happen.** Every finding cites `file:line` and the code path. If you
   can't confirm it, mark it "Needs verification" and say what to check. No speculation.
3. **Review the change, in context.** Start from the diff, then follow data flows outward
   (callers, middleware, config) when a control may live elsewhere. Don't audit the whole repo
   unless asked.
4. **Cite versioned IDs**: `v5.0.0-1.2.5`, never bare `1.2.5`. Look exact IDs up in the CSV; if
   you can't fetch it, cite the chapter and section (e.g. `v5.0.0 V8.2`) and say the ID is
   unverified.
5. **Mark non-applicable chapters N/A with a one-line reason.** Silence is not a pass.
6. **Never print secrets** found in code or config. Give the location and secret type only.

## Step 1: Scope the change

Find what changed. Use whichever applies:

```
git status --short
git diff --stat <base>...HEAD      # branch vs base
git diff <base>...HEAD
git diff                           # uncommitted changes
```

If the caller named files, a PR or a description, use that. Write 3-5 lines: what the feature
does, what data it touches, who can call it (anonymous / authenticated / admin / internal
service), and which trust boundaries it crosses (browser, API, DB, third party, filesystem,
queue).

## Step 2: Choose the level

- Default **L2** for anything with user accounts, personal data, money or admin functions.
- **L1** only for low-risk, public, non-sensitive apps.
- **L3** for high-value systems (payments core, health, critical infrastructure) or on request.

If the project states a target level (README, `SECURITY.md`, `AGENTS.md`), use it. Otherwise
state the level you assumed.

## Step 3: Map the change to chapters

Pick chapters from what the diff actually does. The always-on set is **V1, V2, V8, V15, V16**.

| Chapter | Trigger in the change |
|---|---|
| V1 Encoding and Sanitization | **Always-on.** Output to HTML/JS/SQL/shell/LDAP/XML/templates, deserialization, dynamic queries |
| V2 Validation and Business Logic | **Always-on.** New inputs, workflows, limits, state transitions, money/quotas/inventory |
| V3 Web Frontend Security | HTML/JS/CSS, cookies, CSP/headers, `postMessage`, redirects, third-party scripts |
| V4 API and Web Service | New or changed endpoints, GraphQL, WebSockets, webhooks |
| V5 File Handling | Uploads, downloads, file paths, archives, image/doc processing |
| V6 Authentication | Login, signup, password/MFA/reset flows, API keys, service credentials |
| V7 Session Management | Session creation/expiry/logout, cookies, "remember me", device sessions |
| V8 Authorization | **Always-on.** Any access to data or actions by a user, role or tenant |
| V9 Self-contained Tokens | JWT/PASETO/signed tokens |
| V10 OAuth and OIDC | OAuth/OIDC client, authorization server, resource server, SSO |
| V11 Cryptography | Hashing, encryption, signing, random values, key handling |
| V12 Secure Communication | TLS config, outbound HTTP, service-to-service calls, cert validation |
| V13 Configuration | Env/config, secrets, feature flags, new dependencies/services, build/deploy files |
| V14 Data Protection | PII/sensitive data stored, cached, logged, exported or sent to third parties |
| V15 Secure Coding and Architecture | **Always-on.** New dependencies, concurrency, unsafe code, trust boundaries |
| V16 Security Logging and Error Handling | **Always-on.** Security-relevant events, error paths, log content |
| V17 WebRTC | TURN/STUN, media, signaling |

## Step 4: Review

Open `references/checklist.md` and work through the selected chapters against the diff.

## Step 5: Optional tooling

If the repo already has these, run them on the changed files and fold results in. Don't install
heavy tooling just for this review, and don't block on it.

- Secrets: `gitleaks`, `trufflehog`
- SAST: `semgrep --config auto`, `bandit`, `gosec`, `eslint-plugin-security`
- Dependencies: `npm audit`, `pip-audit`, `osv-scanner`, `cargo audit`
- Tests: the project's existing suite, if the change touches security logic

Tool output is a lead, not a finding. Confirm it in the code before reporting.

## Step 6: Report

Produce the report exactly as specified in `references/report-template.md`, ending with a
verdict. **Any CRITICAL or HIGH finding means FAIL**: the work isn't complete until those are
fixed and the review is re-run on the fix.

## Running it as a gate

Best practice is to run this in a **fresh context** (a separate reviewer agent or a new
session) so the reviewer isn't anchored on the author's assumptions. Hand it only the diff, a
one-line feature description and the target level.

Then act on the verdict:
1. **FAIL**: fix CRITICAL/HIGH findings and re-run on the new diff.
2. **PASS WITH NOTES**: fix or explicitly record the MEDIUM items (issue/TODO with ASVS ID).
3. **PASS**: proceed to mark the task complete and include the verdict in the final summary.

How to wire this into each agent (always-on rule, reviewer prompt) is in the repo README and
`templates/`.

## Limits

- Code-level review against ASVS. It doesn't replace a penetration test, threat model or
  infrastructure audit.
- Runtime, deployment and third-party behavior can't be confirmed from a diff; list these under
  "Not verified".
- IDs and text come from ASVS v5.0.0. If the project moves to a newer release, update the pinned
  version and CSV link above.
