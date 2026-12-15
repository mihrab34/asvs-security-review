#!/usr/bin/env bash
# Install the asvs-security-review skill for one or more coding agents.
# Usage: scripts/install.sh [--user|--project] <agent>...
#   agents: agents (shared: Codex, Copilot, Gemini CLI), claude, copilot, gemini, all
#   --project  install into the current directory (default)
#   --user     install into your home directory
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/.agents/skills/asvs-security-review"
SCOPE="project"; AGENTS=()
for a in "$@"; do
  case "$a" in
    --user) SCOPE="user" ;;
    --project) SCOPE="project" ;;
    -h|--help) sed -n '2,7p' "$0"; exit 0 ;;
    *) AGENTS+=("$a") ;;
  esac
done
[ ${#AGENTS[@]} -gt 0 ] || { echo "Specify at least one agent (or 'all'). See --help." >&2; exit 1; }
[ -f "$SRC/SKILL.md" ] || { echo "Source skill not found at $SRC" >&2; exit 1; }

BASE="."; [ "$SCOPE" = "user" ] && BASE="$HOME"

dest_for() {
  case "$1" in
    agents)  echo "$BASE/.agents/skills" ;;
    claude)  echo "$BASE/.claude/skills" ;;
    copilot) [ "$SCOPE" = "user" ] && echo "$BASE/.copilot/skills" || echo "$BASE/.github/skills" ;;
    gemini)  echo "$BASE/.gemini/skills" ;;
    *) return 1 ;;
  esac
}

[ "${AGENTS[0]}" = "all" ] && AGENTS=(agents claude)

for a in "${AGENTS[@]}"; do
  d="$(dest_for "$a")" || { echo "Unknown agent: $a" >&2; exit 1; }
  mkdir -p "$d"
  rm -rf "$d/asvs-security-review"
  cp -R "$SRC" "$d/asvs-security-review"
  echo "Installed for $a -> $d/asvs-security-review"
done
echo "Done. Add templates/AGENTS-snippet.md to your AGENTS.md to make the review a completion gate."
