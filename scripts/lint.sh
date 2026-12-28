#!/usr/bin/env bash
# lint.sh -- fast static checks for the kit repo. Exit 0 when clean.
# Usage: bash scripts/lint.sh
#   1. bash -n syntax on every shell file
#   2. shellcheck (required when installed; skipped with a warning otherwise)
#   3. skill frontmatter (name + description with Use when), references/ integrity,
#      and .claude/skills/ pointers matching their .agents/skills/ skill
#   4. rules agents-md copies verbatim match the AGENTS.md template
#   5. relative markdown links resolve to files in the repo
set -euo pipefail
cd "$(dirname "$0")/.."
failed=0
fail() { echo "FAIL  $1"; failed=1; }
pass() { echo "PASS  $1"; }

syntax_ok=1
while IFS= read -r f; do
  if ! bash -n "$f"; then fail "syntax $f"; syntax_ok=0; fi
done < <(find scripts templates tests .agents .claude -name '*.sh' -not -path '*/node_modules/*' 2>/dev/null)
if (( syntax_ok )); then pass "bash -n on all shell files"; fi

if command -v shellcheck >/dev/null 2>&1; then
  sc_ok=1
  while IFS= read -r f; do
    if ! shellcheck -S warning "$f"; then fail "shellcheck $f"; sc_ok=0; fi
  done < <(find scripts templates tests .claude -name '*.sh' -not -path '*/node_modules/*' 2>/dev/null)
  if (( sc_ok )); then pass "shellcheck (severity warning)"; fi
else
  echo "SKIP  shellcheck not installed -- install it to enforce (brew/apt install shellcheck)"
fi
read_fm() { awk 'NR==1 && $0=="---" {inside=1; next} inside && $0=="---" {exit} inside {print}' "$1"; }
fm_ok=1
for skill in .agents/skills/*/; do
  name="$(basename "$skill")"
  [ -f "$skill/SKILL.md" ] || { fail "skill $name has no SKILL.md"; fm_ok=0; continue; }
  frontmatter="$(read_fm "$skill/SKILL.md")"
  grep -Eq '^name: [a-z0-9]+(-[a-z0-9]+)*$' <<< "$frontmatter" || { fail "skill $name frontmatter name"; fm_ok=0; }
  grep -Eq '^description:' <<< "$frontmatter" || { fail "skill $name frontmatter description"; fm_ok=0; }
  grep -qi 'use when' <<< "$frontmatter" || { fail "skill $name description needs a Use when trigger"; fm_ok=0; }
  while IFS= read -r ref; do
    [ -e "$skill/$ref" ] || { fail "skill $name missing $ref"; fm_ok=0; }
  done < <(grep -Eo 'references/[A-Za-z0-9_.-]+\.md' "$skill/SKILL.md" | sort -u)
done
# A .claude/skills/ pointer must match its .agents/skills/ skill's frontmatter.
for pointer in .claude/skills/*/SKILL.md; do
  [ -f "$pointer" ] || continue
  name="$(basename "$(dirname "$pointer")")"
  canonical=".agents/skills/$name/SKILL.md"
  [ -f "$canonical" ] || { fail "pointer $pointer has no $canonical"; fm_ok=0; continue; }
  [ "$(read_fm "$pointer")" = "$(read_fm "$canonical")" ] || { fail "pointer $pointer frontmatter differs from $canonical"; fm_ok=0; }
  grep -qF "$canonical" "$pointer" || { fail "pointer $pointer does not name $canonical"; fm_ok=0; }
done
# The rules agents-md copies verbatim must match the template adopters start from.
rules_ok=1
rules=.agents/skills/agents-md/references/operating-rules.md
verbatim="$(sed -n '/<!-- verbatim:start -->/,/<!-- verbatim:end -->/p' "$rules" | sed '1d;$d')"
[ -n "$verbatim" ] || { fail "$rules has no verbatim block"; rules_ok=0; }
while IFS= read -r line; do
  [ -n "$line" ] || continue
  grep -qxF -- "$line" templates/AGENTS.template.md || { fail "$rules differs from the template: $line"; rules_ok=0; }
done <<< "$verbatim"
if (( rules_ok )); then pass "operating rules match the template"; fi
if (( fm_ok )); then pass "skill frontmatter + references"; fi
links_ok=1
while IFS= read -r md; do
  dir="$(dirname "$md")"
  while IFS= read -r raw; do
    [ -n "$raw" ] || continue
    link="${raw#](}"
    link="${link%)}"
    case "$link" in
      http*|'#'*|mailto:*|"") continue ;;
    esac
    target="${link%%#*}"
    [ -z "$target" ] && continue
    [ -e "$dir/$target" ] || { fail "broken link in $md -> $target"; links_ok=0; }
  done < <(grep -oE '[]][(][^)]+[)]' "$md" 2>/dev/null || true)
done < <(find . -name '*.md' -not -path './node_modules/*' -not -path './.git/*' 2>/dev/null)
if (( links_ok )); then pass "markdown relative links resolve"; fi

if (( failed )); then echo "lint: FAIL"; exit 1; fi
echo "lint: OK"
