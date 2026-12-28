# Adding a skill

Add a skill when a workflow has burned you **twice** — that second fire is
the signal that the knowledge needs to live outside someone's head. A skill
is cheaper than a wiki page because agents actually load it.

## Where skills live

| Location | Purpose |
|---|---|
| `.agents/skills/<name>/SKILL.md` | Vendored, committed, travels with the repo — the canonical home |
| `.agents/skills/<name>/references/` | Tier-2 detail loaded only when the SKILL.md tier is insufficient |
| Agent-specific dirs (`.claude/skills/`, …) | Pointer `SKILL.md` with the same frontmatter that names the canonical file, for tools that list skills only from their own path (lint checks it; never a symlink) |
| Upstream catalogs | Installed per machine via `npx skills add <source>` — not required by the repo |

## Add workflow

1. **Pick the source.** Prefer vendoring a battle-tested upstream skill
   ([addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) is a
   good catalog) over writing from scratch. Browse with
   `npx skills add addyosmani/agent-skills --list`.
2. **Vendor it.** Copy `SKILL.md` into `.agents/skills/<name>/` using the
   skill's own name. Per-skill installs do **not** copy repo-level
   `references/` — copy any checklist the skill needs into its
   `references/` and fix relative links.
3. **Adapt the commands.** Replace upstream commands/paths with your repo's
   real gates. Keep the workflow intact; change the wiring.
4. **Check the frontmatter.** `name` matches the directory. `description` is
   third person, puts the main use case first and includes "Use when…". Keep
   it under 1,024 characters, the Agent Skills limit.
5. **Keep it short.** SKILL.md stays under 500 lines, with references linked
   directly from it, one level deep. State the outcome, the constraints and
   the check that proves done. Spell out steps only where the order matters.
   Leave out what a current model already knows and what a linter enforces.
6. **Wire it into `AGENTS.md`.** Add a row to the routing table with *when*
   to load it. A skill that is not in the table does not exist.
7. **Test it on real tasks.** Run one that should trigger it, one that should
   not, and one with and without the skill. If it misses or misfires, fix the
   description. If the result is no better with it, delete the skill. Repeat
   when the model changes.
8. **Commit the skill and the table together.** One change, one review.

## Scaffold

```bash
scripts/new-skill.sh my-skill-name
# creates .agents/skills/my-skill-name/SKILL.md; the script holds the only template
```

## Rules

- **One skill per workflow.** If two skills both claim "tests", agents flip a
  coin. Merge or rename until ownership is unambiguous.
- **Specific beats generic.** "Batch SSE updates into one commit per chunk"
  beats "write performant code".
- **No frozen commands from another repo.** A command that doesn't exist in
  this repo erodes trust in the whole skill; adapt or delete it.
- **No secrets, no client names, no internal URLs** in a vendored skill.
- **References are the tier-2 escape hatch.** Keep the main file skimmable;
  move long tables and exhaustive checklists into `references/`.
- **Prune.** A skill nobody loads is dead weight. If a workflow stopped
  mattering, delete the skill and its routing row in one commit.

## Attribution

Keep the upstream source note in the `SKILL.md` (and add a row to
`CREDITS.md` when vendoring into a repo that tracks credits). MIT/Apache-2.0
skills can be vendored with attribution; state what you changed.
