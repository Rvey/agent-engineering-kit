---
name: deslop
description: "Diff-scoped AI-slop cleanup pass: strip comment slop, defensive-check slop, type-laundering, and style drift from the current branch diff before review. Use when a feature is finished but unreviewed, when review comments flag generated-looking code, or before opening a pull request."
---

# Deslop

Clean only the current branch diff before review. Preserve behavior absolutely.

## Checklist

1. Scope the pass to the branch's own changes: `git diff "$(git merge-base origin/<default-branch> HEAD)"`, plus new untracked files. Never run a repo-wide cleanup.
2. Inspect every changed hunk for:
   - comments a human maintainer would not write, including narration, syntax explanation, and prose that merely restates the code;
   - defensive checks or `try`/`catch` blocks that are abnormal for the surrounding module or protect only imagined states;
   - casts that launder types, especially `as any`, `as unknown as T`, and widen-then-assert flows;
   - redundant intermediate variables or one-use helpers that do not add domain meaning, reduce duplication, or simplify control flow;
   - compatibility shims, aliases, retries, and fallback branches without a named shipped contract and removal plan;
   - naming, control flow, imports, formatting, and other style that conflicts with the surrounding file.
3. Make no functional edits. If cleanup could change behavior, leave it alone and report it instead.
4. Fix a finding inline only when the cleanup is trivial and behavior-neutral. Otherwise note it for the author.
5. If you changed code, not only comments, rerun once the tests that cover the edited files. Undo any cleanup that breaks one; never edit the test to fit.
6. Report the result in 1–3 sentences: what changed, which tests you reran, and any non-trivial item left for review.

Run this pass before the review gate, never instead of it. The review gate
remains the required correctness and safety check.
