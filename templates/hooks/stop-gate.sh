#!/usr/bin/env bash
# stop-gate.sh -- opt-in Claude Code Stop hook: when Claude tries to finish,
# run `.agents/verify.sh --fast` and send failures back to it.
# Enable with: bash .agents/install-hooks.sh . --claude-stop
#   - skips content that already passed, and a clean tree whose HEAD is already
#     pushed
#   - exit 2 returns stderr to Claude (exit 1 would not); three times per turn,
#     then it lets Claude stop and warns the user. CI stays the real gate.
set -euo pipefail

input="$(cat)"
field() { sed -n 's/.*"'"$1"'"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' <<< "$input" | head -n 1; }

# cwd follows Claude into a worktree; CLAUDE_PROJECT_DIR does not.
root="$(git -C "$(field cwd)" rev-parse --show-toplevel 2>/dev/null || true)"
[[ -n "$root" && -f "$root/.agents/verify.sh" ]] || root="${CLAUDE_PROJECT_DIR:-$PWD}"
cd "$root"

state="$(git rev-parse --absolute-git-dir)/kit-stop-gate"
mkdir -p "$state"
session="$(field session_id | tr -cd 'A-Za-z0-9-')"
count_file="$state/count-${session:-none}"

# Tree hash of everything not ignored, built in a throwaway index.
index="$(mktemp "$state/index.XXXXXX")"
trap 'rm -f "$index" "$index.lock"' EXIT
# -p keeps the index mtime, which git needs to notice same-second edits.
cp -p "$(git rev-parse --git-path index)" "$index" 2>/dev/null || rm -f "$index"
tree="$(export GIT_INDEX_FILE="$index"; git add -A >/dev/null 2>&1 && git write-tree 2>/dev/null)" || tree=""
if [[ -n "$tree" ]]; then
  # A clean tree is skipped only when HEAD is already on a remote (CI judges
  # it there); an unpushed commit still gets checked once.
  if [[ "$tree" == "$(git rev-parse -q --verify 'HEAD^{tree}' || true)" ]] \
    && [[ -n "$(git for-each-ref --count=1 --contains HEAD refs/remotes 2>/dev/null)" ]]; then exit 0; fi
  if [[ "$tree" == "$(cat "$state/passed" 2>/dev/null || true)" ]]; then exit 0; fi
fi

if output="$(bash .agents/verify.sh --fast 2>&1 < /dev/null)"; then
  printf '%s\n' "$tree" > "$state/passed"
  rm -f "$count_file"
  exit 0
fi

count=0
if grep -Eq '"stop_hook_active"[[:space:]]*:[[:space:]]*true' <<< "$input"; then
  count="$(cat "$count_file" 2>/dev/null || echo 0)"
fi
if (( count >= 3 )); then
  rm -f "$count_file"
  echo '{"systemMessage":"stop-gate: the fast gates still fail after 3 attempts. This work is not verified; run bash .agents/verify.sh --fast"}'
  exit 0
fi
echo "$((count + 1))" > "$count_file"
{
  echo "Fast gates failed (attempt $((count + 1)) of 3): bash .agents/verify.sh --fast"
  tail -n 40 <<< "$output"
  echo "Fix the cause. Do not edit the gate, its config or the tests to get a pass. If the cause is outside this task, say so and stop."
} >&2
exit 2
