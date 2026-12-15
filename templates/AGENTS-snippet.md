## Security gate (ASVS)

Before marking any feature, bug fix or refactor complete, run the `asvs-security-review` skill
on the diff, preferably in a fresh reviewer agent or session with only the diff, a one-line
feature description and the target level (default L2). Do not report the task done until the
verdict is PASS or PASS WITH NOTES. Fix every CRITICAL/HIGH finding and re-run. Include the
verdict in the final summary.

If your tool does not support skills, follow `.agents/skills/asvs-security-review/SKILL.md`
directly.
