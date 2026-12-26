---
id: code-review
applies-to: all
---

# Code review

Every PR is reviewed by one or two models before the owner merges it. The
reviewer hunts for bugs, the author verifies each finding and fixes it
with a failing test first. The structure comes from
[calendar](https://github.com/nikgraf/calendar).

## Decide

- `review-rounds`: how is a PR reviewed? Options:
  - `two-stage` (default): one or two rounds by the latest Claude Opus,
    then one or two by Codex, both at the highest effort.
  - `single`: rounds by one reviewer only.
  - `none`: no review rounds. Record the reason.
- `pr-complete-check`: should CI fail a ready PR whose body is missing a
  required section? Options: `yes`, `no`. Default: `yes` once the project
  has CI.

## Baseline

- [ ] The author never merges and never pushes to `main`. The owner
      merges, so a PR is finished before it is marked ready.
- [ ] A reviewer definition (`.claude/agents/pr-reviewer.md`) says what to
      review (the branch's diff against its base, each changed file in
      full, then its callers and callees), what counts (bugs a user, a
      test or a later change would hit, listed by the project's own
      classes) and what does not (style, naming, a design the reviewer
      would have preferred). The reviewer never changes the code under
      review. Template:
      [pr-reviewer.md](../templates/code-review/pr-reviewer.md).
- [ ] One script runs one round: `scripts/review.sh <reviewer> [--base <ref>]`.
      It checks `HEAD` out into a throwaway worktree, runs the reviewer
      there and writes the findings outside every worktree. It reviews
      commits only. Template:
      [review.sh](../templates/code-review/review.sh).
- [ ] The reviewers' models and efforts are set in that script and nowhere
      else.
- [ ] Acting on a finding: verify it against the code first. Confirmed: a
      test that fails without the fix, then the fix, then the gate. Not
      holding: one sentence in the PR body on why.
- [ ] A reviewer stops after a round that led to no fix, or after its
      second round.
- [ ] A PR template with fixed sections: a one-sentence opening, what
      changes for the user, how to try it, decisions, tests, the review
      rounds and the outcome of every finding. Template:
      [pull_request_template.md](../templates/code-review/pull_request_template.md).

The [templates' README](../templates/code-review/README.md) lists the
placeholders to fill and where each file goes.

## Deeper

- [ ] A `ship-pr` skill covers the whole path from branch to merge, used
      for every PR from the first edit on. Template:
      [SKILL.md](../templates/code-review/ship-pr/SKILL.md).
- [ ] A self-check list: the bug classes earlier rounds found most, as
      questions to answer from the diff. Run before the first round and
      again on each round's fix commit. A class a round finds that the
      list misses is added in the PR that found it. Template:
      [SELF-CHECK.md](../templates/code-review/ship-pr/SELF-CHECK.md).
- [ ] Findings from the second reviewer are weighed before they are fixed:
      what does it need to happen, what happens then, what would the fix
      take. What is left unfixed is listed in the PR body for the owner.
      Template: [REVIEW.md](../templates/code-review/ship-pr/REVIEW.md).
- [ ] With `pr-complete-check=yes`: a workflow posts a `PR complete`
      commit status on the PR's head. Drafts pass unchecked. Not
      templated: adapt
      [calendar's](https://github.com/nikgraf/calendar/blob/main/.github/workflows/pr-complete.yml).
- [ ] UI changes carry a screenshot per platform in the PR body, hosted on
      a `pr-screenshots` orphan branch, from fixture data only.

## Lessons

- 2026-12, calendar: the reviewer runs in its own worktree so its scratch
  tests cannot end up in a commit and half-done edits cannot break its
  runs.
  [REVIEW.md](https://github.com/nikgraf/calendar/blob/main/.agents/skills/ship-pr/REVIEW.md).
- 2026-12, calendar: a fix is new code. A second round still found
  something real in 76% of rounds, and about one finding in fifty was a
  bug the previous fix had brought in. Hence the self-check on every fix
  commit, and the weighing of corner-case findings.
- 2026-11-16, calendar, counted over its PRs #176 to #335 (1,072
  confirmed findings): Opus's findings held 87% of the time, Codex's 98%. On the 95
  PRs both reviewed, both found real bugs in 51, only Opus in 31, only
  Codex in 1. A Codex round after a clean Opus round found a real bug in
  3 of 24 PRs; after an Opus round that was still finding things, in 61%.
  [REVIEW.md](https://github.com/nikgraf/calendar/blob/main/.agents/skills/ship-pr/REVIEW.md).
- 2026-12, calendar: the class found in the most PRs was words that no
  longer match the code: a comment, a doc line or a PR-body sentence the
  diff made false.
  [SELF-CHECK.md](https://github.com/nikgraf/calendar/blob/main/.agents/skills/ship-pr/SELF-CHECK.md).
- 2026-12, calendar: `PR complete` is a commit status, not a check run.
  GitHub counts every check run on a commit, so a run that failed before
  the body was fixed kept the PR red after a later run passed.
  [pr-complete.yml](https://github.com/nikgraf/calendar/blob/main/.github/workflows/pr-complete.yml).
