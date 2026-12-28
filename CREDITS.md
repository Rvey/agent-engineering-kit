# Credits & upstream sources

This kit is an extraction and adaptation of workflows used in production. The
vendored skills under `.agents/skills/` come from public upstream catalogs and
are adapted (mostly command/path references) for reuse across projects. Each
upstream project keeps its own license; when adapting a skill, keep its
attribution note in the `SKILL.md`.

## Vendored skills

| Skill | Upstream source | License | Notes |
|---|---|---|---|
| `boost-prompt` | [github/awesome-copilot](https://github.com/github/awesome-copilot) `skills/boost-prompt` | MIT | Adapted: Joyride/VSCode APIs replaced with native question tool + chat output; repo grounding and verification steps added |
| `deslop` | [openclaw/agent-skills](https://github.com/openclaw/agent-skills) | MIT | Adapted: internal review-gate and linter references generalized; trimmed/updated December 2026 to current docs |
| `test-audit` | [openclaw/agent-skills](https://github.com/openclaw/agent-skills) + [obra/superpowers](https://github.com/obra/superpowers) `skills/test-driven-development` | MIT | Rewritten: SKILL.md is a short need-a-test decision plus fail-first writing rules (ideas from superpowers, no text copied verbatim) and size limits; the openclaw audit workflow moved to `AUDIT.md` with source-repo commands generalized; campaign doc retained; trimmed/updated December 2026 to current docs |
| `eslint-prettier-config` | [patricio0312rev/skills](https://github.com/patricio0312rev/skills) | MIT | Vendored; rewritten December 2026 for ESLint 10 flat config |
| `fastapi-python` | [Mindrally/skills](https://github.com/Mindrally/skills) | Apache-2.0 | Changed: packaged as a skill; `SKILL.md` rewritten against the official docs; trimmed/updated December 2026 to current docs |
| `performance-optimization` | [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) | MIT | Vendored with `references/optimization-patterns.md` and `references/performance-checklist.md`; trimmed/updated December 2026 to current docs |
| `context-engineering` | [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) `skills/context-engineering` | MIT | Adapted; trimmed/updated December 2026 to current docs |
| `frontend-ui-engineering` | [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) `skills/frontend-ui-engineering` | MIT | Vendored with `references/accessibility-checklist.md`; trimmed/updated December 2026 to current docs |
| `documentation-and-adrs` | [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) `skills/documentation-and-adrs` | MIT | Adapted; trimmed/updated December 2026 to current docs |
| `security-audit` | [cloudflare/security-audit-skill](https://github.com/cloudflare/security-audit-skill) `skills/security-audit` | MIT | Vendored at commit `c1c8a8c` with its phase docs, domain companions, schema, and validators. Changed: description rewritten (with "Use when…" for the trigger lint) to cover security sign-off on changes; `SKILL.md` trimmed to modes, safety rules, principles, and phases, with a plain-words glossary and a sign-off step; full-audit setup, write isolation, prior runs, profiles, and budget moved verbatim to `FULL-AUDIT.md`, which now points at the promotion block in `HUNTING.md` instead of keeping a third copy; `(subagent_type: …)` heading tags and the platform-terminology section dropped; default output directory `~/.security-audit/<repo>/run-<N>`. Phase rules, `report-schema.json`, and validators unchanged. Trimmed/updated December 2026 to current docs; three upstream agent attack classes added to `AI-AND-LLM.md` |
| `python-performance-optimization` | [wshobson/agents](https://github.com/wshobson/agents) `plugins/python-development/skills` | MIT | Changed: `SKILL.md` rewritten; `references/` kept and corrected; trimmed/updated December 2026 to current docs |
| `react-next-performance` | Authored in-house | MIT (this repo) | Written from real production incidents; React Flow section is canvas-specific but generalizes to any canvas library |

## Instruction layer

The `full-setup` skill is authored in this repository and covered by its MIT license.

The `bruh` skill is authored in this repository and covered by its MIT license.
Its rules are grounded in published research cited in
`.agents/skills/bruh/references/research.md`; no text is vendored from those
sources.

The structure of `AGENTS.md` — skill lookup order, task→skill routing,
verification gates, hard rules, review protocol — and the eight performance
guards in `docs/04-performance-guards.md` are extracted from a production
monorepo's agent workflow and generalized for reuse.

## Tooling referenced

- [skills CLI](https://github.com/vercel-labs/skills) (`npx skills add …`) for installing upstream skill catalogs
- [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) — the upstream catalog referenced by the routing rules

## License handling

- Original text in this repository: MIT (see [LICENSE](LICENSE)).
- Vendored skills: their upstream licenses (MIT / Apache-2.0) apply to the
  adapted portions; attribution is preserved in each `SKILL.md` where the
  upstream provided one.
