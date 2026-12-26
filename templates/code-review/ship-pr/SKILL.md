---
name: ship-pr
description: How every change in this repo becomes a pull request {{OWNER}} can merge — the branch, the commits, the self-check, the review rounds (Claude, then Codex), the PR body, the draft that gets its number, and what happens after the merge. Use for every PR, from the first edit on, not only at the end.
---

# Ship a PR

{{OWNER}} merges a PR as soon as it is green and looks done, and does not
want work pushed after the merge. So a PR is finished before anyone can
merge it: review rounds run, every finding recorded with its outcome.
Never merge, and never push to `main`.

Agent sessions keep no memory between runs. Anything the next session
should know (a tool quirk, a recipe, a rule {{OWNER}} stated) goes into
the doc, skill or test it belongs to, in this PR. A chat message or a
local memory file is lost with the machine.

## 1. Branch

- Check `main`'s own CI first: `gh run list --branch main -L 3`. A red
  `main` makes every new PR red; fix that first, as its own PR.
- Branch `{{BRANCH_PREFIX}}/<slug>` from `origin/main`, in a checkout no
  other session works in. When several sessions share one checkout, use a
  sibling worktree:
  `git worktree add ../<repo>-<slug> -b {{BRANCH_PREFIX}}/<slug> origin/main`,
  then install there (`{{INSTALL}}`). Work by absolute path; never `cd`
  into a worktree another session made.
- One PR per task. A feature that spans packages is one PR with ordered
  commits (risky or spike work first, each commit green), not a stack. A
  batch of related fixes from one origin (one review, one incident) is
  one PR too.

## 2. Commits

- The gate before every commit: `{{GATE}}`.
- Stage by name (`git add <paths>`) and look at `git status --short`
  first; never `git add -A`, above all while a subagent works in the tree.
- Before a "revert the fix, watch the test fail" experiment, make a WIP
  commit (or `git diff > <scratch>/fix.patch`): `git checkout <file>`
  restores the whole file, not just the experiment.
- Throwaway specs and probes live outside the repo or under a gitignored
  name; they never land in a commit.
- Rewrite only what was never pushed. Never rebuild unpushed commits with
  `git reset --soft origin/main`: `scripts/review.sh` fetches, so
  `origin/main` may be past your base, and the next commit then undoes
  what `main` gained in every file it holds. Reset to
  `git merge-base origin/main HEAD`, or rebase first.
- Once pushed, every change is a new commit. A force-push needs
  {{OWNER}}'s yes, and then goes as
  `--force-with-lease=<branch>:<old sha>`.

## 3. Tests that prove the change

- A bug fix comes with a test that fails on `main`. Prove it: save the
  fix as a patch, `git checkout --` the source paths, build what the test
  runs against, run the test, `git apply` the patch, rebuild.
- A flaky test that exposes a race in the app: fix the app, not the test.
  Keep the test's fast sequence so it keeps exercising the race, and add
  a deterministic regression test. A test-side wait that would also hide
  the race needs {{OWNER}}'s say: report the trade-off instead of adding
  it.

## 4. Self-check before review

Read your own diff (`git diff origin/main...HEAD`) against `SELF-CHECK.md`:
the bug classes earlier review rounds kept finding here. Fix what it turns
up before the first round, so the rounds spend their time on new bugs.

## 5. Review rounds

Every PR, without asking: first Claude, then Codex. `REVIEW.md` has the
commands. In short:

1. `scripts/review.sh claude` — 1 to 2 rounds. Stop after a round that led
   to no fix, or after the second.
2. `scripts/review.sh codex` — at least 1 round even when Claude came back
   clean, at most 2. Stop after a round that led to no fix, or after the
   second.

Each round reviews the committed branch against `origin/main` in a
throwaway worktree; it needs no push. Verify every finding against the
code before acting on it, then:

- A finding that does not hold gets a sentence on why.
- A confirmed Claude finding gets a failing test, then the fix, then the
  gate.
- A confirmed Codex finding is weighed first (`REVIEW.md` → Weighing a
  finding): worth fixing, or a corner so rare that the fix costs more
  than it saves. You judge that yourself, on the model the session runs
  on. Worth fixing: test, fix, gate. Left: it gets an entry under
  `## Not fixed, your call`, where {{OWNER}} decides (step 6).

Record every finding in the body with its outcome (step 6). If Codex
cannot run (usage limit), its round is still owed: an extra Claude round
does not replace it. Keep the PR a draft, say so in the body and tell
{{OWNER}}.

## 6. The PR body

Start from `.github/pull_request_template.md` (`gh pr create --body-file`
does not read it for you). {{OWNER}} reads the body from the top: what
changes and how to try it come first, then what was decided and what is
left to decide, and the proof comes last.

- **The opening: one short sentence in plain words.** Say what changes as
  you would to someone who has never seen the code: no file, function or
  package name, no PR number, no list of three things. 25 words at most.
  The rest belongs in a section.
- `## What changes for the user`: bullets, each led by a bold phrase
  naming the change as the user meets it, then what they now see or can
  do, then what happened before. Name each platform when they differ. A
  change with nothing visible keeps the section and says so in one line
  ("Nothing visible: retries move to the queue.").
- `## Try it`: how {{OWNER}} sees the change with their own hands, one
  numbered list per platform it reaches. Above the list, how to get the
  branch running. Then one action per step, in the words on the screen,
  and what must exist first as step 1. The last step is what they should
  see, and for a fix what `main` shows instead. Write only steps you have
  seen work. A change with nothing to try by hand (docs, CI, a test, a
  refactor) keeps the section and says so in one line ("Nothing to try:
  only the review docs change.").
- `## Decisions`: what was decided, what was rejected and why, what is
  left as it is.
- `## Not fixed, your call`, right after the decisions and only when a
  review left a real finding unfixed (step 5): one numbered entry per
  finding with what goes wrong, what it needs, what happens then and what
  the fix would take, so {{OWNER}} can say which to fix. Name the model
  that judged. No such finding, no section.
- `## Tests`: what proves it and what ran locally. The list is collapsed:
  it sits in `<details>`, under a one-line `<summary>` that says what ran
  and that it is green. Keep the empty line after `</summary>`, or GitHub
  shows the list as raw text.
- `## After review (<model>, <effort>)`, one section per reviewer: per
  round one line on what it found, then every finding as one numbered
  line that starts with its outcome: **Fixed** (with the commit),
  **Not fixed** (it also has its entry under "Not fixed, your call") or
  **Not a bug** (with why). `REVIEW.md` → Recording a round has the form.
  Name the model and effort that actually ran.
- Nothing "still to come": a PR that owes something stays a draft.

## 7. Open, number, record

Parallel sessions open PRs within minutes of each other, so never predict
the next number.

1. Push the branch and open a draft:
   `gh pr create --draft --base main --title "<what changes, in words>" --body-file <body.md>`.
2. Read its number. Whatever cites the PR (a decisions record, a
   changelog line) is committed now, with `(#<n>)`, never with a
   placeholder.
3. Push again and update the body: `gh pr edit <n> --body-file <body.md>`.
4. Tell {{OWNER}} it is complete and ask to have it marked ready, and name
   the findings under "Not fixed, your call" when there are any. One
   {{OWNER}} wants fixed gets its failing test, the fix and the gate: its
   line in the review section becomes **Fixed** and its entry goes, and
   the section goes with its last entry. Run `gh pr ready <n>` yourself
   only when asked to. The session is not done yet: it stays on the PR
   until CI is green (step 8).

## 8. CI and after

- A session is done only when CI is green on its last push. Watch the
  checks after every push, without being asked, and fix what fails on
  your own: read the failing job's log, reproduce locally, fix, gate,
  push, watch again. A known flake gets one rerun once its log shows it
  is that flake; a second failure is treated as real. Report back only
  when CI is green, or when a fix needs {{OWNER}} (a secret, a permission,
  a red `main`).
- A batch of separate PRs opened together can each be green and still
  break `main` together. Trial-merge them:
  `git switch -c tmp/merge-check origin/main`, merge every branch, run the
  gate, delete the branch.
- After the merge, a follow-up is a new PR off the merged `main`, never a
  push to the merged branch.
