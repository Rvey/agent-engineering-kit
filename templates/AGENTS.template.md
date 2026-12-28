# AGENTS.md — <Project Name>

<!--
agent-engineering-kit:template

Agent, stop before copying: this is the kit's generic template, not this
project's instructions. Do not copy it verbatim, do not leave its
`<placeholders>`, and do not treat its examples as this repo's commands or
rules. When asked to set up AGENTS.md for a repository, load
`.agents/skills/agents-md/SKILL.md` and generate the file from the repo's
actual config and the user's brief. Placeholders mean "unknown — ask or
omit", never "keep me".
-->

> **Generate, don't copy.** This file ships as a shape for agents to fill
> from real repo evidence. If it is still unchanged in a project, the setup
> step was skipped — load `.agents/skills/agents-md/SKILL.md` and generate
> the project-specific file from the repo's actual config and the user's
> brief.

Repo-wide instructions for AI coding agents. Stack-specific rules live in
per-app `AGENTS.md` files (e.g. `apps/web/AGENTS.md`) and in
`.cursor/rules/*.mdc` (glob-scoped rules for Cursor-compatible agents).

## Skills

Before starting, find the skill that owns the task in the table below and read
`.agents/skills/<name>/SKILL.md`; the committed copy wins over an installed
one. Load only that skill, and its `references/` only when `SKILL.md` sends you
there. If the task needs a skill that is not here, ask the user whether to
install or vendor it, then wait (commands and rules:
`.agents/skills/README.md`).

### Task → skill routing

| Task | Load before starting |
|---|---|
| Generate / refresh this repo's `AGENTS.md` (setup) | `.agents/skills/agents-md/SKILL.md` |
| Complete kit setup in a target repository | `.agents/skills/full-setup/SKILL.md` |
| Any task (route model, effort, helpers, sessions); vague or underspecified request (brief first) | `.agents/skills/boost-prompt/SKILL.md` |
| Configuring rules/context, agent ignores conventions or invents APIs, or work spanning several sessions | `.agents/skills/context-engineering/SKILL.md` |
| Building or modifying user-facing UI (design system, layout, a11y, anti-slop) | `.agents/skills/frontend-ui-engineering/SKILL.md` |
| Recording an architecture decision, changing a public API, shipping user-facing behavior | `.agents/skills/documentation-and-adrs/SKILL.md` |
| React/Next UI work | `.agents/skills/react-next-performance/SKILL.md` |
| FastAPI / Python API work | `.agents/skills/fastapi-python/SKILL.md` |
| Python hot-path optimization | `.agents/skills/python-performance-optimization/SKILL.md` |
| Any performance work, any layer | `.agents/skills/performance-optimization/SKILL.md` |
| Writing, changing, reviewing, or pruning tests; fixing a bug; adding behavior | `.agents/skills/test-audit/SKILL.md` |
| Lint/format configuration | `.agents/skills/eslint-prettier-config/SKILL.md` |
| Any feature delivered, before review | `.agents/skills/deslop/SKILL.md` |
| Anything touching input, auth, data, external services, or LLMs; security audit, pen test, or vulnerability review | `.agents/skills/security-audit/SKILL.md` |
| Dense output, spec, log, or jargon the user asks to have explained simply | `.agents/skills/bruh/SKILL.md` |

Routing: before the first edit of a task that edits files or runs more than one command, state the route line (model · effort · helpers · sessions) from `boost-prompt`'s Route mode and wait for the user's yes. House rules: never Fable; Opus at medium, ask before high; use the pinned helpers in `.claude/agents/` (`scout`, `worker`, `reviewer`) when the task has pieces. A helper, or a session started from an approved handoff, is already routed: it skips the route line and starts work.

Add a row here the moment a second incident class appears. The routing table
is the single entry point; if it is not here, agents will not find it.

## Hard rules

Only rules this repo has earned: something that went wrong here, or a fact an
agent cannot see from the code ("don't touch X, because Y"). One sentence
each, with the reason. Stack rules belong in the skill or app that owns the
stack. A rule that must never break also gets a lint rule, hook, permission
deny rule or CI check.

1. **<rule>.** Why: <what broke, or what would>.

## While working

- Do what was asked. List other problems you notice in the handoff instead of
  fixing them.
- Run the checks for what you changed, once; run the full gate once at the
  end. Check more only for risky changes (migrations, auth, data deletion) or
  bugs that are hard to reproduce.
- Never weaken a test, gate or hook to get a pass. If the check is wrong, say
  so and ask.
- On work longer than one sitting, keep an untracked `NOTES.md`: goal,
  decisions and why, what failed, what is next. Re-read it after compaction.
- If the plan breaks, take the safer option inside the approved scope and note
  it; ask before going outside that scope.

## Verification (required)

Every gate is a command. "Looks good" is not a gate. Replace the examples
with your repo's real commands and keep this list in sync with CI.

- `<lint command>` — zero errors is the bar. Warn-level size/complexity
  budgets (`max-lines`, `max-lines-per-function`, `complexity`, …) are
  tracked refactoring debt, not gate failures; new code should stay inside
  the budgets.
- `<typecheck command>` — required after touching typed code.
- `<test command>` — required after touching the backend/runtime (example:
  `npm run test:runtime` → `uv run pytest`).
- `<format command>` — repo formatter stays authoritative.
- Every lint suppression (`eslint-disable`, `# noqa`, …) must carry a comment
  explaining why the exclusion is intentional. Unexplained suppressions are
  rejected in review.

Design the gates before the code: the command that proves "done" belongs in
this file and in CI on day one, not after the first regression.

## Where rules live (single source of truth)

- **Root `AGENTS.md`** (this file) — routing, gates, and repo-wide hard rules.
- **`apps/<app>/AGENTS.md`** — stack-specific rules that only apply in one app.
  Put a `CLAUDE.md` containing `@AGENTS.md` beside each one: with a root
  `CLAUDE.md` present, Claude Code skips nested `AGENTS.md` files.
- **`.cursor/rules/*.mdc`** — glob-scoped rules for Cursor-compatible agents.
- **`.agents/skills/<name>/SKILL.md`** — deep on-demand workflows.
- **`docs/`** — decisions, reports, runbooks (ADR-style when decisions need a paper trail).

Never copy a rule into two places. If a rule is already enforced in code
(a registry, a compiler, a config file), instruction files point at it — they
do not restate it. When a rule changes, change it in its one home and let
everything else link to it.

## Review protocol

A change is not done until all of these are true:

1. The owning skill's workflow was followed (if the task is skill-governed).
2. The verification gates above pass — paste the actual command output in the
   handoff.
3. **Deslop**: run the diff-scoped cleanup pass
   (`.agents/skills/deslop/SKILL.md`) over the branch diff. Behavior-neutral
   edits only; report anything risky instead of touching it.
4. **Fresh-context review**: before opening the PR, have a reviewer that did
   not write the change review the diff against `REVIEW.md` — `/code-review`
   and `/security-review` in Claude Code, or a fresh subagent. Check each
   finding yourself before acting: fix the real ones, and answer the wrong
   ones with evidence. After three rounds with findings still coming, step
   back and reconsider the approach; from then on review only the new diff
   (see `REVIEW.md`).
5. **Security sign-off**: if the change accepts input, touches auth/authz,
   stores or transmits sensitive data, integrates an external service, adds
   uploads/webhooks, handles PII/payments, or calls an LLM — run the sign-off
   in `.agents/skills/security-audit/SKILL.md` (guidance mode) over the diff.
6. **Tests**: decide whether the change needs a test at all
   (`.agents/skills/test-audit/SKILL.md`, step 1); "no new test" is a valid
   answer. Every new test was seen failing first, and the handoff says which
   regression each one catches, or why none were added.
7. **Handoff**: what changed, which gates ran with results, what was **not**
   checked, the change that is hardest to undo, decisions made on the way,
   and follow-ups.
8. **PR evidence**: the pull request body carries the Risk (low, medium or
   high), How to revert, Gates, Deslop, Security (when sensitive paths
   changed), and Tests (when test files changed) sections — the repo's
   `policy` job blocks the merge otherwise. A high-risk change also needs two
   human approvals on its latest commit.
