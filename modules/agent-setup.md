---
id: agent-setup
applies-to: all
---

# Agent setup

One instruction file every coding agent reads, and a rule that what a
session learns ends up in the repo. Worth it from the first commit.

## Decide

- `agents`: which agents work in this repo? Options: `claude`, `codex`,
  others by name. Default: `claude` and `codex`. Decides which folders the
  skills are linked into.

## Baseline

- [ ] `AGENTS.md` at the root holds every instruction for agents.
- [ ] `CLAUDE.md` is the single line `@AGENTS.md`. No instruction lives in
      `CLAUDE.md` itself.
- [ ] `AGENTS.md` has these sections, in this order: what the project is
      (two or three sentences), how to work here (workflow, what to ask
      the owner before doing), the commands that must pass before a
      commit, a map of the folders, the hard rules.
- [ ] The gate before every commit is one line that can be copied and run.
- [ ] `AGENTS.md` states that reusable knowledge goes into the doc, skill
      or test it belongs to, in the same PR, and never into session
      memory.

## Deeper

- [ ] A size limit for `AGENTS.md`, stated in the file, so agents read all
      of it, and a test that fails when the file grows past it.
- [ ] Skills live in `.agents/skills/<name>/SKILL.md`, and each agent's own
      folder links to them (`.claude/skills/<name>`), so there is one copy.
- [ ] An "ask before" list for what costs money, reaches real accounts or
      cannot be undone.
- [ ] A decisions log (`docs/decisions.md`): what changed, why, what was
      rejected, the PR number, in a fixed maximum of lines per record.
- [ ] Longer guides live in `docs/` and `AGENTS.md` links to them, so the
      hard rules stay short.

## Lessons

- 2026-12, calendar: `AGENTS.md` is capped at 30 KiB so agents read all of
  it, with a size test in `scripts/agentsSize.test.ts`. Guides live in
  `docs/` and skills, linked from it.
  [AGENTS.md](https://github.com/nikgraf/calendar/blob/main/AGENTS.md).
- 2026-12, calendar: agent sessions keep no memory between runs, and a
  local memory file is lost with the machine. So a tool quirk, a recipe or
  a rule the owner stated goes into the doc, skill or test it belongs to,
  in the PR that met it.
  [ship-pr skill](https://github.com/nikgraf/calendar/blob/main/.agents/skills/ship-pr/SKILL.md).
