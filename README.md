# asvs-security-review

A Claude Code skill that reviews a finished feature, bug fix or change against the
[OWASP ASVS 5.0.0](https://github.com/OWASP/ASVS) and returns a findings report with
requirement IDs (e.g. `v5.0.0-1.2.5`) and a **PASS / PASS WITH NOTES / FAIL** verdict.

Use it as a gate: run it before a feature, fix or refactor is declared done, ideally from a
fresh sub-agent so the reviewer isn't anchored on the author's assumptions.

## What it does

- Scopes the change from the git diff and picks an ASVS level (default L2)
- Maps the change to the relevant ASVS chapters (V1, V2, V8, V15, V16 always run)
- Applies a per-chapter review checklist and optionally runs scanners you already have
  (gitleaks, semgrep, npm audit, pip-audit, ...)
- Reports findings with `file:line` evidence, impact, fix and confidence
- Read-only by default: it reports, it doesn't edit your code

## Install

Project-level (shared with your team via git):

```bash
mkdir -p .claude/skills
git clone https://github.com/<your-user>/asvs-security-review /tmp/asvs-sr
cp -r /tmp/asvs-sr/.claude/skills/asvs-security-review .claude/skills/
```

Personal (all your projects):

```bash
mkdir -p ~/.claude/skills
cp -r .claude/skills/asvs-security-review ~/.claude/skills/
```

## Use it

Directly:

> Run the asvs-security-review skill on the changes in this branch.

From a sub-agent before finishing work:

> Use the asvs-security-review skill. Review `git diff main...HEAD` (feature: <description>).
> Target level L2. Read-only. Return the report with a verdict.

Make it automatic by adding this to your project's `CLAUDE.md`:

```
Before marking any feature, bug fix or refactor complete, spawn a sub-agent that runs the
asvs-security-review skill on the diff. Do not report the task done until the verdict is PASS
or PASS WITH NOTES, and include the verdict in your final summary.
```

## Limits

This is a code-level review. It does not replace a penetration test, a threat model or an
infrastructure audit, and it can't confirm runtime or third-party behavior from a diff.
Checklist wording is a paraphrase; the skill tells the reviewer to confirm exact requirement
IDs against the pinned v5.0.0 CSV.

## Feedback

Try it on a real change and open an issue with what was noisy, missed or unclear.

## Attribution and license

Requirement IDs refer to the OWASP Application Security Verification Standard
(CC BY-SA 4.0). This repository is an independent project and is not endorsed by OWASP.
Licensed under MIT, see `LICENSE`.
