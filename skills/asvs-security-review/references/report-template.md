# Report format and severity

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
