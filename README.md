# asvs-security-review

An agent skill that reviews a finished feature, bug fix or change against the
[OWASP ASVS 5.0.0](https://github.com/OWASP/ASVS) and returns a findings report with
requirement IDs (e.g. `v5.0.0-1.2.5`) and a **PASS / PASS WITH NOTES / FAIL** verdict.

It uses the open `SKILL.md` format, so the same skill works in Claude Code, OpenAI Codex,
GitHub Copilot and Gemini CLI. For tools without skills support, use the `AGENTS.md` fallback.

Use it as a gate: run it before a feature, fix or refactor is declared done, ideally in a
fresh reviewer agent or session so the reviewer isn't anchored on the author's assumptions.

## What it does

- Scopes the change from the git diff and picks an ASVS level (default L2)
- Maps the change to the relevant ASVS chapters (V1, V2, V8, V15, V16 always run)
- Applies a per-chapter checklist and optionally runs scanners you already have
- Reports findings with `file:line` evidence, impact, fix and confidence
- Read-only by default: it reports, it doesn't edit your code

## Layout

```
skills/asvs-security-review/           # single source of truth
  SKILL.md                             # workflow (short, loaded when triggered)
  references/checklist.md              # per-chapter prompts (loaded on demand)
  references/report-template.md        # report format, severity, verdict rule
.agents/skills/asvs-security-review    # symlink to the above (Codex, Copilot, Gemini CLI)
.claude/skills/asvs-security-review    # symlink to the above (Claude Code)
templates/AGENTS-snippet.md            # paste into AGENTS.md to make it a gate
templates/reviewer-prompt.md           # prompt for a fresh reviewer agent
scripts/install.sh                     # copies the skill into each agent's folder
```

## Where each agent looks

| Agent | Project path | User path | Status |
|---|---|---|---|
| Claude Code | `.claude/skills/` | `~/.claude/skills/` | Native |
| OpenAI Codex | `.agents/skills/` | `~/.agents/skills/` | Per [Codex docs](https://developers.openai.com/codex/skills) |
| GitHub Copilot | `.github/skills/`, `.claude/skills/` or `.agents/skills/` | `~/.copilot/skills/` or `~/.agents/skills/` | Per [GitHub docs](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-cloud-agent/add-skills) |
| Gemini CLI | `.gemini/skills/` or `.agents/skills/` | `~/.gemini/skills/` | Per third-party reports, not tested here |
| Cursor and others | use the `AGENTS.md` fallback below | | Not tested here |

Paths change as these tools evolve. If a skill isn't discovered, check your agent's current
docs for its skills folder.

## Install (no clone needed)

**GitHub CLI** (`gh skill`, needs a recent `gh`):

```bash
# Claude Code, this project
gh skill install mihrab34/asvs-security-review asvs-security-review --agent claude-code
# Codex, this project (also shared by Copilot and Gemini CLI)
gh skill install mihrab34/asvs-security-review asvs-security-review --agent codex
# GitHub Copilot, for all your projects
gh skill install mihrab34/asvs-security-review asvs-security-review --agent github-copilot --scope user
```

`--scope project` is the default (run it inside your git repo); `--scope user` installs into
your home directory. Pin a release with `asvs-security-review@<tag>` once tags exist.
See the [`gh skill install` docs](https://cli.github.com/manual/gh_skill_install).

**Manual, no tools:** download the repo as a ZIP from GitHub, then copy the
`skills/asvs-security-review/` folder into your agent's skills folder (see the table above).

**From a clone:**

```bash
git clone https://github.com/mihrab34/asvs-security-review /tmp/asvs-sr
/tmp/asvs-sr/scripts/install.sh agents claude         # project-level
/tmp/asvs-sr/scripts/install.sh --user agents claude  # personal, all projects
```

Agent names: `agents` (shared folder for Codex, Copilot, Gemini), `claude`, `copilot`,
`gemini`, or `all` (= `agents` + `claude`).

## Make it a gate

Add `templates/AGENTS-snippet.md` to your project's `AGENTS.md`. Codex, Copilot and several
other agents read `AGENTS.md`. Claude Code reads `CLAUDE.md`, so add this line there:

```
@AGENTS.md
```

For a fresh-context review, give a reviewer agent or new session the prompt in
`templates/reviewer-prompt.md`.

## Using it without skills support

If your tool has no skills feature, point it at the file directly:

> Follow `.agents/skills/asvs-security-review/SKILL.md` to review `git diff main...HEAD`.

## Limits

This is a code-level review. It doesn't replace a penetration test, a threat model or an
infrastructure audit, and it can't confirm runtime or third-party behavior from a diff.
Checklist wording is a paraphrase; the skill tells the reviewer to confirm exact requirement
IDs against the pinned v5.0.0 CSV.

## Feedback

Try it on a real change and open an issue with what was noisy, missed or unclear, and which
agent you used.

## Attribution and license

Requirement IDs refer to the OWASP Application Security Verification Standard
(CC BY-SA 4.0). This repository is an independent project and is not endorsed by OWASP.
Licensed under MIT, see `LICENSE`.
