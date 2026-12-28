---
name: boost-prompt
description: "Routes every task to a model, effort, helper agents and sessions, and turns vague requests into a structured brief before coding. Route mode: one line per task (Claude model, effort, scouts/workers/reviewers, separate sessions). Brief mode: interrogate scope, ground in repo, emit a markdown brief with that execution plan for the user to confirm. Never writes code. Use when starting any task, when a request is underspecified or ambiguous, or when choosing a model, effort level, subagents or sessions."
---

# Boost Prompt — Route Every Task, Brief the Vague Ones

## When to use

- **Route:** any task that edits files or runs more than one command.
- **Brief:** scope, deliverables, constraints or the done-check are missing,
  or the request is a one-liner ("fix auth", "make it faster").

## When NOT to use

- A pure question or a one-line answer: no route line needed.
- Emergency hotfix where the user says "skip questions, just do it": skip
  the brief, still show the route line and wait for a yes.
- A helper, or a session started from an approved handoff: it is already
  routed, so it starts work.

## Route mode

Before the first edit, state one line and wait for the user's yes:

```text
Route: <model> · <effort> · <agents> · <sessions> — <reason, at most 8 words>
```

Example: `Route: sonnet · medium · worker + reviewer (sonnet) · own session — spec'd flag, own commit`.

Pick each field with [Execution plan](#execution-plan). Changing the plan
later follows [Confirm before running](#confirm-before-running) step 5.

## Brief workflow

1. **Ground in the repo first.** Read the likely owner area (or send
   one scout) for the rules that govern it (registries, shared contracts,
   layer boundaries) and its verification gates. Never ask what the code can
   answer.
2. **Interview with the native question tool, one question at a time.** Start
   with the question whose answer would change the design most, and put your
   best guess first as the recommended option. Cover only what is missing:
   outcome, what is out of scope, what must not change, and the check that
   proves it done. You may offer a one-level-larger version of the task as an
   option ("fix this test" -> "fix all flaky tests"); never do it unasked.
   Stop when the remaining answers would not change the work.
3. **Write the brief: outcome, constraints, done-check.** Keep it short and
   leave the route open, because prescribed steps block better approaches.
   Spell out steps only where order matters (a release, a migration).
4. **Size the execution plan** from the agreed scope, using the rules in
   [Execution plan](#execution-plan). Never ask the user for it; recommend.
5. **Emit the brief as markdown in chat and ask for the yes** as in
   [Confirm before running](#confirm-before-running). Until then: no code, no
   helper except the read-only scout from step 1, no new session, no model or
   effort change.

## Brief template

```markdown
## Objective
<1-2 sentences>

## Scope
- In: <areas/files>
- Out: <explicit non-goals>

## Deliverables
- <observable behavior 1>
- <observable behavior 2>

## Constraints
- Must not change: <API contract, data, UX, files>
- <perf/security limits>

## Done when
- <one check that fails now and passes when done: a test, a number, a screenshot, a comparison with the previous version; once agreed, the agent never edits this check to get a pass>
- Extra checking: <only for migrations, risky changes or hard-to-reproduce bugs; otherwise "none">

## Execution plan
- Model: <haiku | sonnet | opus> — <reason, at most 8 words>
- Effort: <low | medium | high> — <reason>
- Agents: <helpers: each one's job, agent (scout | worker | reviewer) and model> — <reason>
- Sessions: <each session's job, model + effort, files; or "this one"> — <reason>
- Unsure: <fields the user should check, or "none">

## Open questions
- <only what still blocks execution>
```

## Execution plan

Pick the cheapest model that still does the job well, and split the work
wherever the task has pieces.

### House rules

These override every table and model guide:

1. **Never Fable.** Do not use or recommend any Fable model, for a session
   or a helper. The top tier is Opus.
2. **Opus runs at medium.** High effort or above on Opus needs the user's
   explicit yes first. Put it under Unsure, ask, and wait; never pick it
   silently, even for "think hard".
3. **Split by default.** Recommend separate sessions and helpers whenever
   the task has pieces ([Agents and sessions](#agents-and-sessions)).
   Single is the exception, and every split still needs the user's yes.

### Judge the work, not the message

- Size by amount of work and cost of a mistake, not message length or whether
  it is code. "Review the whole repo" is short and never low.
- Low effort is only for work that needs no planning: a direct answer, one or
  two trivial tool calls (a lookup, a rename, a one-line fix), or quick
  exchanges where the user reviews each result.
- An answer to a question in the last reply ("B", "yes", "option 2") takes the
  effort of the work it starts, not of the word. "Yes" to one small action is
  low; approving a plan takes the plan's effort.
- Pushback, a correction, or an addition to work in progress keeps that work's
  effort. Never drop to low for it.
- The user's own words win, within the house rules: "quick question" means
  low; a named model or effort is used as given, except Fable (refuse) and
  Opus at high (confirm first).

### Model

| Model | Claude | Use for |
|---|---|---|
| haiku | Haiku 5.5 | Scout helpers: search files, read logs, summarize, classify. Lookups and renames. Work where a wrong answer is cheap to spot |
| sonnet | Sonnet 5.6 | Well-scoped work against a clear spec: a bug fix, a flag, a feature iteration. Docs, release notes, repeated reviews. Half the Opus price |
| opus | Opus 5.6 | Default when unsure. Unclear root cause, multi-PR features, architecture, large refactors and migrations, careful reviews, security or data paths, hard-to-revert work, computer use |

A clear spec alone does not mean sonnet: migrations and performance work
stay on opus. Other tools: map the three rows to their own small, default
and largest allowed model.

The model is for the session or helper that **starts** the work. Do not
switch models mid-session: each model keeps its own prompt cache, so the
first request on the new model re-reads the whole chat at full price. When
the plan names a different model from the current chat, start a new
session on it with a handoff. A fresh chat with nothing cached yet may
switch for free. Low-effort single tasks (a lookup, a rename, a one-line
fix) run in the current chat on its model: a new session costs more than
the task.

### Effort

| Effort | Use for |
|---|---|
| low | Quick answer, a trivial edit, or fast back-and-forth where the user checks each result |
| medium | Normal work, and every Opus session or helper by default |
| high | Haiku or Sonnet on a large multi-step job or a costly mistake. On Opus only after the user's yes |

Effort levels are calibrated per model and do not carry over. When a model
row changes, rerun a few real past tasks at each level the house rules allow,
more than once, comparing quality, cost, time and your fixes. Propose a change
to this table only if a different level passes every time.

### When the result is not good enough

Escalate in this order, one step at a time:

1. Ask the agent what it would have needed to see to get this right first
   time, then supply it: a log, a doc, access, or a check it can run itself.
2. Raise Haiku or Sonnet one effort step in the same session, or move up to
   Opus at medium in a new one.
3. At Opus medium, stop and ask the user before Opus at high. There is no
   step past Opus.

### Agents and sessions

Recommend a split for every piece that fits a row. Helpers come back into this
chat; a session has its own context and its own outcome (a branch, a PR).

| When the task has… | Recommend |
|---|---|
| A search or read where only the answer matters | `scout` helpers (haiku), one per area, in parallel |
| Independent pieces in different files | One `worker` helper (sonnet) or session per piece, each in its own worktree |
| Any code change | A `reviewer` helper with a fresh context after the edit: sonnet for spec'd work, opus at medium for sensitive paths |
| A piece that ends in its own commit or PR | Its own session with a self-contained handoff |
| Next work that differs from what this chat just finished | A new session instead of this chat |
| One answer, one tiny edit, or one change across shared files | Single, in this chat: splitting would cost more than the work |

Pinned helpers live in `.claude/agents/`: `scout` and `Explore` (haiku,
read-only), `worker` (sonnet), `reviewer` (opus, medium). Any other helper
must be started with an explicit model. Never start a Fable helper, and ask
the user before an Opus helper at high effort.

Rules for every split:

- Code edits and judgment calls stay with the main session or a worker; a
  scout's answer comes back unchecked, so it never decides.
- Each session gets a self-contained handoff, since it does not see this
  chat: objective, files in scope, constraints and the Done-when check.
  Copy them from the brief; do not write "see above".
- A reviewer is the exception: give it the requirement and the diff, never the
  author's reasons why the code works. On sensitive paths, name a second fresh
  reviewer in the plan to disprove each finding by running code, and act only
  on the ones that survive.
- Writers that touch the same files never run at the same time. In Claude
  Code, start each parallel worker with `isolation: "worktree"`. It branches
  from the remote default branch, not this chat's HEAD, unless
  `worktree.baseRef` is `"head"`: set that when the pieces build on unmerged
  commits, and commit those first.
- Name where the pieces meet: which session merges or checks the combined
  result, and in what order.

In Claude Code, `/clear` with a handoff note also counts as a new session.

### When unsure

Pick opus at medium, keep the split the task shape suggests, and list the
field under Unsure. Never inflate effort "to be safe". Examples: [CASES.md](CASES.md).

## Confirm before running

One yes covers the whole setup. Ask it together with the route line or the
brief, not again afterwards:

1. Show the setup: the route line, or the brief's Execution plan. Name every
   helper and session with its job and files, and mark the Unsure fields.
2. Ask one question with the native question tool: **Run as planned**,
   **Change the setup** or, for a brief, **Change the brief**.
3. On a change, revise, show it and ask again. Never run on a partial answer,
   silence, or an approval given for an earlier version.
4. Start only the helpers and sessions the user approved. Show each session's
   handoff before that session starts.
5. Mid-run, ask again only for what the approved plan did not name: an extra
   session or helper, a bigger model, Opus above medium, or files outside
   Scope. For any other choice inside the plan, take the safer option, note
   what and why, keep going, and report it at the end.

On a long run, post a short progress update when a major part starts or the
plan changes.

## Rules

- Prefer extending existing owner-boundary coverage over new scaffolding;
  say so in Constraints when relevant.
- If the user answers "use your judgment", fill the gap explicitly in the
  brief and move on — don't re-ask that question.
- Upstream: `github/awesome-copilot` `skills/boost-prompt`. Execution-plan
  rules adapted from `HeyCubit/effortless` (MIT) and Anthropic's "Which Claude
  model should you build with?" (November 2026), with the house rules above.
