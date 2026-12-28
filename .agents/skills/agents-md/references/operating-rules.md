# Operating rules to copy verbatim

The kit's own rules for every generated `AGENTS.md`. `scripts/lint.sh` in the
kit fails when this copy and `templates/AGENTS.template.md` differ.

<!-- verbatim:start -->
Routing: before the first edit of a task that edits files or runs more than one command, state the route line (model · effort · helpers · sessions) from `boost-prompt`'s Route mode and wait for the user's yes. House rules: never Fable; Opus at medium, ask before high; use the pinned helpers in `.claude/agents/` (`scout`, `worker`, `reviewer`) when the task has pieces. A helper, or a session started from an approved handoff, is already routed: it skips the route line and starts work.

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
<!-- verbatim:end -->
