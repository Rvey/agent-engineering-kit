---
name: full-setup
description: "Complete Agent Engineering Kit adoption in an existing repository. Use when asked to set up the kit end to end, make a repository agent ready, or finish onboarding after bootstrap."
---

# Complete repository setup

The deliverable is a working local verification loop and, on GitHub, CI and
required checks. A copied template or green policy check alone is incomplete.

## Workflow

1. **Inspect the target.** Read its existing `AGENTS.md`, repo instructions,
   manifests, lockfiles, CI, hooks, and Git remote. Record real lint, type,
   test, and build commands. Read-only inspection comes before installation.
2. **Install safely.** If needed, run the kit's `scripts/bootstrap.sh` against
   the repository, with `--dry-run` first when the target has existing hooks,
   workflows, or instruction files. Existing files are preserved; a rerun
   fills missing skill files. Do not use `--force` on authored instructions,
   workflow files, or custom skills without comparing them first. If a file
   conflicts, merge it.
3. **Generate instructions and gates.** Follow
   `.agents/skills/agents-md/SKILL.md` to write project-specific `AGENTS.md`
   and executable `.agents/verify.sh`. Start `.agents/verify.sh` from the
   closest `.agents/verify-templates/` starter (shell, node, python) and
   replace every `SETUP:` line with a command traced to real config; an
   unedited starter is not a setup. Ask the user only for facts the repo
   cannot answer. Never invent commands or retain template placeholders. If a
   gate class has no real command yet, report that gap explicitly.
4. **Wire CI.** The copied `.github/workflows/gates.yml` runs the full
   verification script. Add only the toolchain setup the repo actually needs
   (language version, cache); the full pass of `.agents/verify.sh` installs
   dependencies from the lockfile. Keep policy and gates separate, and run
   both in CI. On a non-GitHub host, use its equivalent pipeline instead.
5. **Install the local fast gate.** Run `.agents/install-hooks.sh`
   after `.agents/verify.sh` works, or `.agents/setup-check.sh . --fix` to
   scaffold the missing pieces first. If another hook manager or hook already
   exists, integrate `bash .agents/verify.sh --fast` there instead of
   replacing it.
6. **Offer the Claude Code Stop hook (optional).** Once
   `bash .agents/verify.sh --fast` is green, offer the opt-in hook that sends
   the agent back when a check fails as it tries to finish. Run
   `bash .agents/install-hooks.sh . --claude-stop` only after the user says yes. Then
   prove it works: break a check on purpose, confirm the hook sends you back,
   and undo the break. Details are in the
   [loop-enforcement doc](https://github.com/Rvey/agent-engineering-kit/blob/main/docs/07-loop-enforcement.md).
7. **Record how to run the app.** Skip for libraries with nothing to launch.
   Write a repo skill at `.agents/skills/run-app/SKILL.md`, with `name` and a
   "Use when" description, covering install, start, test data, one flow that
   should work, one that should fail, and what evidence to keep. It must work
   headless from a fresh clone. Run it once, then add its row to the
   `AGENTS.md` routing table. For Claude Code, also add
   `.claude/skills/verify/SKILL.md` that points to it, which replaces the
   bundled `/verify`; `/run-skill-generator` can draft the recipe.
8. **Configure review ownership.** For GitHub, copy
   `.github/CODEOWNERS.example` to `.github/CODEOWNERS` with real handles.
   Derive those from existing CODEOWNERS or repository teams when possible;
   ask if ownership is unknown. Remove irrelevant example paths. Then fill in
   the `REVIEW.md` starter from the same evidence: what counts as a failure
   in this repo, per-area rules and owners, and paths reviewers skip. Delete
   its template comment; `setup-check.sh` fails until you do. Leave the kit's
   `CLAUDE.md` as is; if the repo already had one, ask to add an `@AGENTS.md`
   line, or Claude Code will not load `AGENTS.md`.
9. **Verify locally.** Run the full verification script, the fast hook gate,
   and `.agents/setup-check.sh .`. Fix failures before
   declaring local setup ready. Review the generated instructions for
   commands that have no config source. For Claude Code users, suggest
   `/doctor prompt-audit` (v2.1.283 or later) now and after every model
   change; it proposes edits and applies nothing until asked.
10. **Verify remote enforcement.** With the user's repository access, require
    `gates / verification gates` and `policy / loop evidence` in branch
    protection, plus pull requests, code owner review, resolved conversations,
    and dismissing stale approvals. The kit's
    [loop-enforcement doc](https://github.com/Rvey/agent-engineering-kit/blob/main/docs/07-loop-enforcement.md)
    lists each setting. If the repo has fewer than two maintainers, lower
    `HIGH_RISK_APPROVALS` in `policy.yml` and say so in the handoff.
    Read settings back through the host API or UI; a workflow file alone does
    not make a check required. If access is missing, report the exact setting,
    repository, and reason it remains open. Never claim remote readiness from
    local checks alone.

## Handoff

Report the evidence map for gate commands, the actual local check output,
whether the app was started and driven, whether the Stop hook was installed,
whether both CI jobs ran, remote settings verified, and any remaining work.
Use `LOCAL READY` and `REMOTE READY` only when each has been observed.
