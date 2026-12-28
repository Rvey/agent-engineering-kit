# Changelog

Notable changes to the Agent Engineering Kit. Versions follow semantic
versioning once tagged; entries land under Unreleased until then.

## Unreleased

### Best-practice audit (December 2026)

Based on Anthropic's Opus 5.6 and model-evaluation guides, Addy Osmani's
Claude Code articles, and the current official docs.

Added

- Opt-in Claude Code Stop hook: `.agents/install-hooks.sh . --claude-stop`
  runs `verify.sh --fast` when Claude tries to finish and returns failures up
  to three times per turn. It skips content already checked and never edits an
  existing `.claude/settings.json`.
- `full-setup` records how to run the app as a repo skill, so agents prove a
  change in the running app, not only in tests.
- `--update` also refreshes unedited kit scripts (hooks installer, setup check,
  pre-commit, verify starters, policy script).
- `setup-check.sh` fails when `CLAUDE.md` does not import `AGENTS.md`.
- docs/07: optional deny rules and `/goal`; docs/09: recurring chores.

Changed

- `boost-prompt`: Opus 5.6 and Sonnet 5.6, one interview question at a time
  with a best guess, a done-check in the brief, one confirmation instead of
  two, effort re-tested when a model changes. Four `CASES.md` rows, one of them
  held out (16), were relabelled because a scout cannot run git or profilers.
- The `AGENTS.md` template drops eight React rules every stack received, and
  adds scope, bounded checking and working notes.
- `reviewer` tries to disprove its own findings; at most five nits. After three
  rounds with failures, reconsider the approach.
- `context-engineering`, `eslint-prettier-config` (ESLint 10 flat config),
  `fastapi-python`, `python-performance-optimization` and
  `performance-optimization` cut to current guidance.
- `actions/checkout` v7; both shipped workflows run on `merge_group`.

Fixed

- The policy check accepted an untouched PR template and an unedited verify
  starter. Both now fail.
- `verify.sh --fast` for Node ran `npm ci` on every commit.
- Edits to `verify.sh`, `.githooks/`, agent settings and `CODEOWNERS` now count
  as high risk.

Upgrading: `--update` does not touch files you own or may have edited. Merge by
hand from the kit: the routing and "While working" parts of
`templates/AGENTS.template.md`, `.claude/agents/*.md`, `policy.yml`,
`gates.yml` and `CODEOWNERS.example`. Rerun `bootstrap.sh` to add
`stop-gate.sh`.

### Removed

- Claude Code routing hooks (`.claude/hooks/kit-*.sh`) and the kit's
  `.claude/settings.json`. They ran on every prompt and every helper call,
  which was too heavy. The routing rule is now one line under the routing
  table in `AGENTS.md` and the template. Bootstrap no longer installs the
  hooks or settings, and `setup-check.sh` no longer checks them or `jq`.
  Adopters who installed them can delete `.claude/hooks/kit-*.sh` and the
  hooks block from `.claude/settings.json`.

### Added

- Enforced model routing for Claude Code. `boost-prompt` now has a Route
  mode for every task (one line: model, effort, helpers, sessions) beside the
  Brief mode for vague ones. Bootstrap installs `.claude/`: a
  `.claude/skills/boost-prompt` pointer so Claude Code lists the skill,
  pinned helper agents (`scout` and `Explore` on Haiku, `worker` on Sonnet,
  `reviewer` on Opus at medium), a prompt hook that adds a routing reminder,
  and an agent hook that refuses a helper with no known model, any Fable
  helper or unreadable input (fail closed, needs `jq`) and asks the user
  before an Opus helper above medium. Agents and `settings.json` are copied
  only when missing; hooks are kit-owned `kit-*.sh` files that `--update`
  refreshes. The guard reads each helper's model and effort from its
  definition in `.claude/agents/` (project, then user), and treats forks as
  the session model. A symlinked `.claude/` is skipped with a note.
  `setup-check.sh` flags missing or unwired hooks and a missing `jq`;
  `lint.sh` checks that `.claude/skills/` pointers match their skill's
  frontmatter.

- PR risk tiers and revert plans. The PR template and `policy` job require
  `## Risk` (its first word low, medium or high) and `## How to revert`.
  The job forces `high` when the diff
  touches `SENSITIVE_PATTERNS` or the new `HIGH_RISK_PATTERNS` (CI and release
  workflows, the policy script, hooks, installers), and a high-risk PR then
  needs `HIGH_RISK_APPROVALS` (default 2) human approvals on its latest
  commit. Bot approvals, the author and approvals before the last push don't
  count; the job re-runs on `pull_request_review`, one run per PR at a time.
  These checks are off in `policy-check.sh` unless `policy.yml` sets
  `RISK_SECTION` and `HIGH_RISK_APPROVALS`, so an older workflow keeps its
  old behaviour with the new script.
- `REVIEW.md` and `CLAUDE.md` starters: bootstrap copies them only when
  missing and never overwrites them, even with `--force`. `REVIEW.md` says
  what counts as a failure, per-area rules, paths to ignore and how to report
  (file and line, a count or "No issues found", three review rounds at most);
  `setup-check.sh` fails until it is filled in. `CLAUDE.md` imports
  `AGENTS.md`. The kit has its own `REVIEW.md`.
- A fresh-context review step in the review protocol (template and root
  `AGENTS.md`): `/code-review`, `/security-review` or a fresh subagent
  reviews the diff against `REVIEW.md` before the PR.
- `docs/09-shipping-and-rollback.md`: merge queues, feature flags, internal
  users first, staged rollout, one-step reverts, and incidents and reverts as
  the reviewer's test set.
- `scripts/install.sh`: one-line remote install
  (`bash <(curl -fsSL …/scripts/install.sh)`). Downloads the kit tarball to a
  temp dir, runs `bootstrap.sh` with the given arguments, and cleans up.
  `AGENT_KIT_REF` pins a version, `AGENT_KIT_SHA256` verifies the download,
  `AGENT_KIT_TARBALL` uses a local tarball (offline and tests).
- `bootstrap.sh` install options: `--preset minimal|standard|full` picks a
  bundle, `--skills <csv|all>` installs a subset, `--list-skills` prints the
  skill names, `--interactive` runs a guided install (gum/fzf pickers when
  available, numbered prompts otherwise), `--no-agents-md` skips the
  template, and `--yes` skips the final confirmation. Options and the target
  directory can come in any order. Prompts read from the terminal and fail
  closed when there is none.
- Running `bootstrap.sh` with no arguments in a terminal opens a menu
  (install, update skills, list skills); any argument keeps it
  non-interactive. `AGENT_KIT_NO_TTY=1` forces the no-terminal path.
- `bootstrap.sh --update`: compares an existing install's skills with the
  kit and prompts to update changed skills, add all new skills, do both, or
  choose skill by skill. Non-interactive with `--yes` or `--skills`; honours
  `--dry-run`; touches only `.agents/skills/` and keeps local extra files.
- Vendored `security-audit` from
  [cloudflare/security-audit-skill](https://github.com/cloudflare/security-audit-skill)
  (MIT, commit `c1c8a8c`) with its phase docs, domain companions,
  report schema, and zero-dependency Node validators.
  Listed in the template routing table, skill catalogs, README, and CREDITS.
- `bruh` skill: turns dense LLM output, specs, logs, and unfamiliar-domain
  jargon into short, ADHD-friendly explanations for engineers. It keeps the
  real terms and explains the mechanism so the reader learns, with each rule
  tied to research in `references/research.md`.
- Vendored `context-engineering`, `frontend-ui-engineering` (with
  `references/accessibility-checklist.md`), and `documentation-and-adrs` from
  [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) (MIT).
  Bootstrap copies them into adopters via the existing skills loop; the
  template routing table, skill catalog, README, and CREDITS list them.
  `performance-optimization` was already vendored from the same catalog and
  verified current (only the intentional `references/` link rewrite differs).
- `templates/verify/` starters for shell, Node, and Python repositories, copied
  into adopters as `.agents/verify-templates/`. Each carries `SETUP:` markers
  on the lines a human still has to edit.
- `scripts/lint.sh` — shell syntax, shellcheck, skill frontmatter, and
  markdown link checks, all in one fast command.
- `docs/08-troubleshooting.md` — symptom-to-fix guide for adoption and CI
  failures.
- `CHANGELOG.md` (this file).

### Changed

- `boost-prompt` execution plans name real models (haiku, sonnet, opus)
  instead of fast, balanced and deep, and follow three house rules: never
  Fable; Opus at medium, with high only after the user's yes; separate
  sessions and helpers by default whenever the task has pieces (scouts for
  searches, one worker per independent piece, a fresh reviewer after code
  changes, own session for work with its own commit). Opus is the default
  when unsure. An escalation order replaces "raise effort": self-check, then
  a step up, then ask before Opus at high. `CASES.md` is relabelled for
  these rules, held-out rows included, and gains four rows (23–26).
- `boost-prompt` briefs end with an execution plan: a model tier (fast,
  balanced, deep; haiku, sonnet, opus on Claude), a reasoning effort (low to
  xhigh), subagents, and separate sessions for context, each with a short
  reason and an Unsure line. It never recommends switching models
  mid-session, keeps subagents at medium effort or above, and picks the
  smaller option when unsure. Nothing runs until the user confirms the setup
  (run, change the setup, or change the brief); every subagent and session
  needs its own yes, and anything outside the approved plan is asked again.
  `CASES.md` holds 22 labelled examples, 5 held out, to check rule changes.
- docs/07 now requires conversation resolution and dismissing stale
  approvals, says bot approvals never count, and documents the risk tiers.
  `CODEOWNERS.example` adds release and install paths, `CLAUDE.md` and
  `REVIEW.md`. `full-setup` fills in `REVIEW.md` and checks those settings.
  Existing installs: a plain bootstrap rerun adds `CLAUDE.md` and
  `REVIEW.md`. For the new PR template, `policy.yml` and `policy-check.sh`,
  copy them from the kit's `templates/github/` and merge your edits; don't
  use `--force`, which also replaces your `AGENTS.md` and `gates.yml`.
- `security-audit` is now the kit's only security skill; the vendored
  `security-and-hardening` skill (addyosmani/agent-skills) and its two
  reference files are removed. `security-audit` adds a "security sign-off on a
  change" step in guidance mode, which the template routing row, review
  protocol, workflow Stage 6, and root `AGENTS.md` now point at. Its
  `SKILL.md` drops from 194 to about 90 lines: full-audit setup, write
  isolation, prior runs, profiles, and budget moved verbatim to `FULL-AUDIT.md`;
  the unused `subagent_type` heading tags and platform-terminology section are
  gone; the default output directory is `~/.security-audit/<repo>/run-<N>`.
  Phase rules, `report-schema.json`, and the validators are unchanged. The
  `standard` bootstrap preset installs `security-audit` instead. Existing
  installs keep their old `security-and-hardening` copy until
  `bootstrap.sh --update` removes it: it does so only with `--yes` or a yes at
  the prompt, and only when every file matches a hash the kit shipped
  (`scripts/retired-skills.txt`); edited copies stay. The same rule
  refreshes `.agents/skills/README.md` when it is an unedited older kit
  version (`scripts/shipped-files.txt`). It then lists the `AGENTS.md` and
  kept README lines that still name the old skill, and `setup-check.sh` fails
  while `AGENTS.md` routes to a missing `SKILL.md`.
- `test-audit` rewritten to stop test bloat. `SKILL.md` is now a short
  writing guide: decide first whether the change needs a test ("no new test"
  is the default for refactors, docs, and config), write each test fail-first
  (ideas from obra/superpowers `test-driven-development`, MIT), one behavior
  per test at about 30 lines, real code over mocks. The pruning workflow moved
  to `AUDIT.md`; `CAMPAIGN.md` only has its links and one
  source-repo path updated.
- `README.md` reorganised: Quickstart, Generate AGENTS.md and Usage come
  first, under a navigation bar; "Why this exists" is rewritten and "What's
  inside" moved to the bottom.
- The `policy` job requires a `## Tests` PR section when test files change,
  and a `Ratio:` line when added test lines exceed twice the added production
  lines (`TEST_PATTERNS`, `TEST_RATIO_MAX`, `TEST_RATIO_MIN_LINES` in
  `policy.yml`). The PR template and template review protocol ask for it.
- The kit now dogfoods its own setup. `AGENTS.md` at the repository root is
  this project's real instruction file, generated from its layout; the file
  shipped to other repositories moved to `templates/AGENTS.template.md` and
  keeps the `agent-engineering-kit:template` marker. Bootstrap copies the
  template.
- `scripts/bootstrap.sh` accepts `--dry-run`, which prints every copy and skip
  decision without writing to the target.
- `scripts/setup-check.sh` gained `--fix` (scaffold `verify.sh`, install the
  fast hook), `--strict` (require a clean tree and a configured remote), and
  `--kit` (check the kit checkout itself). Every `TODO` line now prints its fix.
- `scripts/setup-check.sh` treats a `.agents/verify.sh` containing `SETUP:` as
  incomplete, so an unedited starter cannot pass for a working gate.
- `.github/workflows/kit.yml` runs static checks, `actionlint` (pinned to
  `rhysd/actionlint:1.7.12`), the kit self-check, and the install smoke test.
- Four vendored skill descriptions gained an explicit `Use when` trigger:
  `boost-prompt`, `deslop`, `fastapi-python`, `test-audit`. The lint check now
  enforces one.

### Fixed

- `policy-check.sh` failed open in three ways: a root-level file such as
  `vite.config.ts` globbed `*.ts` down to that one file and skipped nested
  suppressions; git-quoted non-ASCII paths dodged the sensitive-path match
  and the suppression scan; and renaming a file out of `auth/` listed only the
  new path. It now reads unquoted NUL-separated names with `--no-renames`,
  splits `SCAN_EXTENSIONS` without globbing, and keeps raw filenames on one
  `::error::` line.
- `bootstrap.sh --force` wrote through a hard-linked destination, overwriting
  the linked file even outside the target. It now refuses hard-linked and
  non-regular destinations.
- `CODEOWNERS.example` and docs/07 now cover `/.github/scripts/`: the policy
  job runs the PR's own checker, so only Code Owner review stops a PR from
  rewriting it.
- `reference/advanced-patterns.md` link inside
  `.agents/skills/python-performance-optimization/references/details.md`
  resolved to a non-existent nested path.

### Verified

- `bash tests/setup-smoke.sh` covers reruns, force behaviour, hook conflicts,
  readiness, policy failure cases, `--dry-run`, the kit self-check, and
  `--fix` scaffolding.
