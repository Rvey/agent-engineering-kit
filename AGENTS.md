# AGENTS.md -- agent-engineering-kit

> Kit repo, not a product app. This file describes THIS repo (shell tooling, docs, vendored skills). The distributed template for other repos lives at templates/AGENTS.template.md -- do not copy this file into other projects. Bootstrap copies the template, then the agents-md skill generates project-specific instructions from target-repo evidence.

Shell + docs repo. No runtime, no build, no package manager. Gates below mirror .github/workflows/kit.yml.

## Skills

Skill lookup: the vendored copy at .agents/skills/<name>/SKILL.md is authoritative. When a task needs a skill that is neither installed nor vendored, browse the catalog (npx --yes skills@1.12.2 add addyosmani/agent-skills --list; needs Node 22.20+), ask the user whether to install or vendor it, then wait. Never start skill-governed work with no skill loaded.

### Task -> skill routing

| Task | Load before starting |
|---|---|
| Refresh this repo instructions | .agents/skills/agents-md/SKILL.md |
| Adopt kit into another repo end-to-end | .agents/skills/full-setup/SKILL.md |
| Any task: route model, effort, helpers, sessions; vague request: brief first | .agents/skills/boost-prompt/SKILL.md |
| New skill scaffold or edit | scripts/new-skill.sh + docs/05-adding-a-skill.md |
| Touch input/auth/data/external/LLM paths | .agents/skills/security-audit/SKILL.md (guidance mode) |
| Add/change tests | .agents/skills/test-audit/SKILL.md |
| Feature done, before review | .agents/skills/deslop/SKILL.md |

Routing: before the first edit of a task that edits files or runs more than one command, state the route line (model · effort · helpers · sessions) from boost-prompt's Route mode and wait for the user's yes. House rules: never Fable; Opus at medium, ask before high; use the pinned helpers in .claude/agents/ (scout, worker, reviewer) when the task has pieces. A helper, or a session started from an approved handoff, is already routed: it skips the route line and starts work.

React/FastAPI/perf skills are vendored examples for target repos, not for changes in this kit repo. Do not apply their stack rules here.

## Hard rules

1. Never clobber adopter files. Bootstrap fills missing files; --force overwrites only kit-owned paths, never extra local files. Hooks install refuses when a hook or core.hooksPath already exists.
2. Fail closed. Missing/invalid .agents/verify.sh or unavailable PR diff is a policy failure, never a pass.
3. Template stays template. templates/AGENTS.template.md keeps the template marker and placeholders. Root AGENTS.md never contains placeholders.
4. One source of truth. Routing lives here; skill detail lives in SKILL.md; behavior lives in scripts. Docs link, never restate.
5. Bash safety. Shell files start with set -euo pipefail, quote expansions, refuse symlink parents/destinations in install paths.

## Verification (required)

Run from repo root. All must pass:

- bash tests/setup-smoke.sh -- disposable-repo install, rerun, hooks, readiness, and policy regression (slow, authoritative).
- bash scripts/lint.sh -- syntax (bash -n), shellcheck, skill frontmatter + references check, markdown link check.
- bash scripts/setup-check.sh --kit -- template marker kept, root AGENTS.md has no placeholders. Without --kit it runs the adopter checks and always fails here.
- actionlint .github/workflows/kit.yml -- workflow syntax when actionlint is installed.
- git diff --check -- no whitespace errors.

While editing, run only lint.sh. Run the full list once at the end.

Suppression rule: every shellcheck disable= must carry an explaining comment. Unexplained suppressions fail review.

## Where rules live

- Root AGENTS.md (this file) -- routing, gates, hard rules for this repo.
- REVIEW.md -- what reviewers check here: failure classes, paths to ignore, reporting format.
- templates/AGENTS.template.md -- shape shipped to other repos.
- .agents/skills/*/SKILL.md -- deep workflows.
- .claude/ -- Claude Code wiring shipped to adopters: boost-prompt pointer, pinned helper agents.
- docs/ -- playbooks and runbooks. CONTRIBUTING.md -- contributor steps.
- scripts/ -- behavior. Instruction files point at scripts, never duplicate logic.

## Review protocol

1. Owning skill workflow followed, if skill-governed.
2. Gates above pass -- paste actual command output in handoff.
3. Deslop pass over branch diff (behavior-neutral edits only).
4. Fresh-context review against REVIEW.md: /code-review (and /security-review for sensitive paths) or a fresh subagent. After three rounds with findings still coming, step back and reconsider the approach; from then on review only the new diff (see REVIEW.md).
5. Security sign-off if sensitive paths changed.
6. Test audit if tests changed.
7. Handoff: what changed, gates with results, risk (low/medium/high), how to revert, follow-ups.
8. PR body carries Risk, How to revert, Gates, Deslop (+ Security, Tests when those paths change). No policy job runs in this repo, so the reviewer checks it.
