# Code review templates

The files of the [code review module](../../modules/code-review.md),
generalized from [calendar](https://github.com/nikgraf/calendar). They
assume `review-rounds=two-stage`.

## Where each file goes

| Template                                               | In the project                           |
| ------------------------------------------------------ | ---------------------------------------- |
| [pr-reviewer.md](pr-reviewer.md)                       | `.claude/agents/pr-reviewer.md`          |
| [review.sh](review.sh)                                 | `scripts/review.sh`, executable          |
| [ship-pr/SKILL.md](ship-pr/SKILL.md)                   | `.agents/skills/ship-pr/SKILL.md`        |
| [ship-pr/REVIEW.md](ship-pr/REVIEW.md)                 | `.agents/skills/ship-pr/REVIEW.md`       |
| [ship-pr/SELF-CHECK.md](ship-pr/SELF-CHECK.md)         | `.agents/skills/ship-pr/SELF-CHECK.md`   |
| [pull_request_template.md](pull_request_template.md)   | `.github/pull_request_template.md`       |

Link the skill into each agent's own folder
(`ln -s ../../.agents/skills/ship-pr .claude/skills/ship-pr`), and name
it in the project's `AGENTS.md` as the way every PR is made.

The reviewer runs in a fresh checkout of `HEAD`, so commit the reviewer
definition before the first round.

## Placeholders

Fill these when copying. Afterwards `grep -rn '{{' <the copied files>`
finds nothing. Text in `<angle brackets>` stays: the author of a PR fills
it in each time.

| Placeholder           | What goes there                                                                 | In calendar                                                        |
| --------------------- | ------------------------------------------------------------------------------- | ------------------------------------------------------------------ |
| `{{PROJECT}}`         | The project's name.                                                             | Solunivo                                                           |
| `{{PROJECT_SUMMARY}}` | One sentence: what it is, its targets, its core.                                | a client-only calendar app: an Expo iOS app and an Electron macOS app over a shared Effect v4 TypeScript core |
| `{{OWNER}}`           | Who merges and decides.                                                         | Nik                                                                |
| `{{SEAMS}}`           | The boundaries a change can cross, as a comma list.                             | rpc contract, op queue, sync engine, the Apple bridges, IPC, the two apps |
| `{{BUG_CLASSES}}`     | The project's own bug classes, one list item each. Delete the line when there are none yet. | provider dispatch; dates and time zones; the two platforms drifting apart |
| `{{GATE}}`            | The commands that must pass before every commit, as one line.                   | `pnpm check && pnpm knip && pnpm typecheck && pnpm test`           |
| `{{TEST_ONE}}`        | The command that runs one test file.                                            | `pnpm exec vp test run <file>`                                     |
| `{{INSTALL}}`         | The command that installs dependencies in a fresh worktree. May be empty in `review.sh`. | `pnpm install --frozen-lockfile --offline \|\| pnpm install --frozen-lockfile` |
| `{{REVIEWER_RUNS}}`   | What the Claude reviewer may run, as Claude Code permission rules joined by commas. May be empty. | `Bash(pnpm test:*),Bash(pnpm typecheck:*),Bash(pnpm exec vp test:*)` |
| `{{BRANCH_PREFIX}}`   | The prefix of task branches.                                                    | `todo`                                                             |

`review.sh` keeps both values in single quotes, so they cannot contain a
single quote.

## Check before the first round

- The models at the top of `review.sh` are the ones in calendar's script on
  2026-12-26 (`opus`, `gpt-6-astra`, both at `xhigh`). Set the current
  ones there, and nowhere else.
- `DEFAULT_BASE` in `review.sh` is `origin/main`. The skill files say
  `main` and `origin/main` throughout: replace them if the project's
  default branch differs.

## Adapting

- **`review-rounds=single`**: keep one reviewer. In `SKILL.md` step 5 and
  in `REVIEW.md`, drop the other reviewer's round and the weighing rule's
  restriction to Codex (decide whether every finding is weighed, or
  none). Drop its `## After review` section from the PR template.
- **Other steps a project adds to the skill**, each as its own numbered
  step before the review rounds or the PR body: the hook check of the
  [react-tla module](../../modules/react-tla.md), screenshots, a
  decisions record. Calendar's
  [ship-pr skill](https://github.com/nikgraf/calendar/blob/main/.agents/skills/ship-pr/SKILL.md)
  has all three.

## Not templated

- **The `PR complete` check.** Calendar's
  [workflow](https://github.com/nikgraf/calendar/blob/main/.github/workflows/pr-complete.yml)
  and its script read that project's own body sections and file layout.
  Write it once the project's PR body has settled.
- **Screenshot capture and hosting**, which differ per target.
