# Working with the project checklist

This repo holds what Nik's projects have in common and what they learned:
one markdown file per practice, picked per project through a short
questionnaire. [start.md](start.md) is the root. Nothing here is built or
run; the files are the product.

An agent uses this repo in one of four ways. Find yours below.

## Start a new project

1. Read [start.md](start.md). Ask its three questions: new or existing,
   which targets, how deep.
2. Collect the modules that apply: every file in `modules/` whose
   `applies-to` names one of the project's targets (or is `all`). Add the
   target files in `targets/` and the combo files in `combos/` that match.
3. Ask each module's **Decide** questions in the order of the tree in
   `start.md`, parents first. Skip a question a module says is forced by
   an earlier answer, and say which answer forced it. After each answer,
   drop the modules whose `requires` no longer match.
4. Write `project-checklist.md` into the project (format below).
5. Work through the open items, one module at a time. Tick an item only
   when it is done in the project. An item that links to a template: copy
   the file to the place its folder's README names and fill every
   `{{PLACEHOLDER}}`.

Ask the questions in small batches, not all at once. Offer the module's
default first where it has one.

## Adopt it in an existing project

Steps 1 to 3 as above, with one difference: before asking a Decide
question, look whether the project already answers it (a dependency, a
file, a line in its `AGENTS.md`). State what you found and ask only to
confirm. In step 4, tick what the project already has and leave the gaps
open. Do not change the project to match a module without being asked:
the list of gaps is the result.

## Sync a project with newer lessons

`project-checklist.md` records the commit of this repo it was taken from.
Diff each adopted module since that commit
(`git diff <commit> HEAD -- modules/<id>.md`), show what changed, add the
new items as open, and update the recorded commit. Check for modules that
exist now and apply to the project's targets but are missing from its
file.

## Bring a lesson back

A project that learns something worth keeping adds it here, in the module
it changes:

- A new rule becomes a checklist item under Baseline or Deeper.
- The reason goes under **Lessons**, with the date, the project and a link
  to the PR or doc that shows it.
- A lesson that fits no module gets a new one. Keep a module to one
  practice a project can adopt or skip on its own.

## `project-checklist.md` in the project

```markdown
# Project checklist

Source: https://github.com/nikgraf/project-checklist at <commit sha>
Targets: electron, expo

## Answers

- package-manager: bun
- ui-framework: react (forced by expo)
- review-rounds: two-stage

## Do first

- [ ] package-manager: a minimum release age of at least 2 days is set

## agent-setup (baseline + deeper)

- [x] `AGENTS.md` at the root holds every instruction
- [ ] ...

## Skipped

- tla-ts: no state machine outside React yet
```

One section per adopted module, with its items copied as they were at the
recorded commit. A skipped module that applies gets a line with the
reason, so the next sync does not ask again.

## Module format

```markdown
---
id: react-tla
applies-to: [web-app, electron, expo]
requires: [ui-framework=react]
---

# Title

One or two sentences: what the practice is and when it pays off.

## Decide
- `answer-key`: the question, its options in backticks, the default.

## Baseline
- [ ] ...

## Deeper
- [ ] ...

## Lessons
- 2026-12, calendar: what happened and what it changed. [Source](url).
```

- `id` equals the file name. `applies-to` is a list of target ids from
  `start.md`, or `all`. `requires` lists `answer-key=value` pairs from
  Decide sections of other modules; leave it out when there are none.
- A Decide question exists only where projects really differ. A practice
  every project follows is a Baseline item, not a question.
- An item says what must be true in the project, so that it can be
  checked: "`CLAUDE.md` is the single line `@AGENTS.md`", not "set up
  Claude".
- An item that starts with `**Important:**` must not be skipped or put
  off. In the project's `project-checklist.md` these items are copied
  into a `## Do first` section above the modules, and they are done
  before any other item of their module.
- Do not invent items or lessons. A gap is marked `TODO:` with what is
  missing.

## Rules for editing this repo

- When a module's `applies-to` or `requires` changes, update the tree in
  `start.md` in the same commit.
- Keep relative links working: they are how a reader walks the tree.
- This repo is public. Link to public sources only, and keep private
  project details out of lessons.
