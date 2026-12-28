# Skill catalog

A skill is a `SKILL.md` file with YAML frontmatter (`name`, `description` with
a "Use when…") plus a workflow and verification gates. Agents load the one
skill that owns the task instead of guessing a process. The linked catalog is
what ships in this kit; the routing table in `AGENTS.md` is what makes agents
actually find them.

## What ships

The catalog, with load triggers and tier-2 files, is [`.agents/skills/README.md`](../.agents/skills/README.md).

## How loading works

1. The agent reads the routing table in `AGENTS.md` and picks the **one**
   skill that owns the task.
2. It reads that `SKILL.md` in full.
3. Only when the SKILL.md tier is insufficient does it open specific
   `references/` sections (not whole files, not unrelated skills).
4. Skill-governed work never starts without the skill loaded. If a needed
   skill is missing, the agent asks before improvising.

## Installed vs vendored

- **Vendored** — committed under `.agents/skills/`, travels with the repo.
  These always win: read the committed copy, never re-fetch upstream.
- **Installed** — pulled from a public catalog into the agent environment
  (`npx skills add addyosmani/agent-skills`). Use for skills that are useful
  but not required by the repo's rules.

When a skill proves essential to a repo, vendor it (copy `SKILL.md` + the
`references/` it needs) and wire it into `AGENTS.md`. See
[05-adding-a-skill.md](05-adding-a-skill.md).
