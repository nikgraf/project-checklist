# Review rounds

{{OWNER}}'s standing rule: every PR gets 1–2 rounds by the latest Claude
Opus at xhigh effort, then 1–2 rounds by Codex at xhigh, at least one of
them even when Claude came back clean. Rounds run in that order; don't
ask whether to run them. A Codex finding that holds is weighed before it
is fixed (Weighing a finding, below).

## Running a round

```sh
scripts/review.sh claude            # Claude round
scripts/review.sh codex             # Codex round
scripts/review.sh codex --base <ref>   # against another base (default origin/main)
```

The script fetches the base, checks the current `HEAD` out into a
throwaway detached worktree, installs dependencies there, runs the
reviewer in it and removes it afterwards. The reviewer never sees your
working tree, so its scratch tests can't end up in your commit and your
half-done edits can't break its runs. It reviews commits only: commit
first. The findings land in
`<git common dir>/reviews/<branch>-<reviewer>-<time>.md`, and the script
prints the path.

- **Claude** runs headless as the `pr-reviewer` agent
  (`.claude/agents/pr-reviewer.md`, its instructions and output format)
  with the model and effort set in the script. Pin a full model id with
  `REVIEW_CLAUDE_MODEL` only to repeat a run. A Claude session may run
  the same agent as a subagent instead, but then it shares your worktree:
  stage by name and keep your edits away from the files it reads until it
  reports. That is also the way when the script ends in "OAuth session
  expired and could not be refreshed": the CLI's own sign-in has lapsed
  ({{OWNER}} signs it in again with `claude`, then `/login`), while the
  session's subagents still run.
- **Codex** runs `codex review --base <base>` with the model and
  `model_reasoning_effort` set in the script (`REVIEW_CODEX_MODEL`
  overrides the model). The script pins `review_model` too, which would
  otherwise win over `model` for a review, and a log whose header names
  another model exits 1: that round does not count. Codex reads
  `AGENTS.md` on its own. Findings follow its last `codex` line as
  `- [P1|P2|P3] title — path:line` plus a paragraph. It writes and
  deletes its own ad-hoc tests. Its sandbox cannot listen on sockets, so
  suite runs that need one fail with `listen EPERM`: noise, not findings.
- A Codex round takes 5–60 minutes depending on the diff. Run it in the
  background and keep working on what doesn't touch the reviewed code.
- The script exits 3 when Codex stopped on its usage limit ("You've hit
  your usage limit … try again at …"). That round did not happen. The
  limit often lifts before the time it names: retry later. If it still
  holds when everything else is done, the PR stays a draft with
  "Codex round owed: usage limit until <time>" in its body, and
  {{OWNER}} hears about it.

## Acting on findings

1. Verify each finding against the code: read the path end to end, and
   where it's cheap, reproduce it. Expect findings to be real, but never
   fix one you have not confirmed.
2. A finding that does not hold: one sentence in the body on why
   (**Not a bug**).
3. A confirmed Claude finding: a test that fails without the fix, then
   the fix, then the gate. One commit per round's fixes is fine. A
   reviewer's suggested fix is a suggestion: check every caller and every
   producer of the path it touches before adopting it. The next round
   reviews the fix too.
4. A confirmed Codex finding is weighed first (next section). Worth
   fixing: as in 3. Left: no test and no fix; it is recorded as
   **Not fixed** and listed under `## Not fixed, your call`, where
   {{OWNER}} decides.
5. Before the next round, run `SELF-CHECK.md` again on the fix commit
   alone: a fix brings in the next round's bug often enough, and the same
   bug often sits in a sibling path.
6. Next round on the new `HEAD`. Stop that reviewer after a round that
   led to no fix (nothing found, nothing that holds, or nothing worth
   fixing: the code is the one it just read), or after its second.

## Weighing a finding

Some findings hold only in a corner: two devices changing one thing
within the same sync, a crash between two writes, an answer a server has
not been seen to give. Fixing each of them is not free. A fix is new
code, and the next round finds bugs in fixes too. So a Codex finding that
holds is weighed before it is fixed. The session judges on its own model;
there is no extra run.

Answer three questions, each in a sentence you could show {{OWNER}}:

1. **What does it need?** Something people do in an ordinary week, or
   several unlikely things at once? Name them.
2. **What happens then?** Lost or wrong data, a wrong write, a crash, a
   screen that stays stuck, data shown that should be hidden. Or a glitch
   that a reload or a second try puts right.
3. **What would the fix take?** A few lines on the path this PR already
   changes, or new state, a new mechanism, a redesign of what the PR
   built.

Fix it when one of these is true:

- People get there in ordinary use.
- The fix is small and local. Fixing is then cheaper than listing.
- It costs data, writes something wrong, crashes or shows hidden data,
  and the fix needs no new mechanism. Rare is not enough to leave a loss
  that a few lines prevent.

Leave it only when none of them is true: it needs a rare coincidence,
the fix is more than a few lines, and either it puts itself right or
costs the user little, or only new state or a new mechanism would fix
it. An older bug the PR neither caused nor made worse is weighed the
same way, and its entry says it is older. If you cannot say what it
needs and what happens then, you have not understood it yet: read on,
or fix it.

A finding left unfixed is not dropped. It gets an entry under
`## Not fixed, your call`, the section right after the body's decisions,
with the three answers and the loss first when there is one, and
{{OWNER}} decides. A confirmed Claude finding left on purpose (an older
bug this PR does not touch) is listed there the same way. One that
{{OWNER}} wants fixed gets its failing test, the fix and the gate, and
moves into its review section as **Fixed**.

## Recording a round

One section per reviewer, named after what actually ran. Per round one
line on what it found, then every finding as one numbered line that
starts with its outcome. The numbers count on through the section's
rounds, so "Codex 3" names one finding.

A finding is one line with no list under it, and anything else a section
says (how a round was run, a note) is a plain paragraph. A finding that a
later round or the other reviewer reports again keeps its first number
and gets no second line: that round's own line says so ("**Round 2**
found Codex 2 again and nothing new."), and its entry under "Not fixed,
your call" cites every report ("Claude 3, Codex 2").

- **Fixed** in `<sha>`: what went wrong and for whom, then what the fix
  does.
- **Not fixed**: what goes wrong. It has its entry under "Not fixed,
  your call".
- **Not a bug**: what the reviewer said, and why it does not hold.

The findings below are made up, to show the form:

```md
## After review (<Claude model>, xhigh)

**Round 1** found two.

1. **Fixed** in `b89274da`: an item dropped onto a collapsed list landed at its end. The drop now reads the list's order first.
2. **Not a bug**: "the fake never answers 410". It does for a token older than the reset, and the test above proves it.

**Round 2** found nothing.

## After review (Codex, <model>, xhigh)

**Round 1** found two.

1. **Fixed** in `c41f09aa`: a change made offline was sent twice after a restart. The op keeps its id across the restart.
2. **Not fixed**: an edit saved while another device removes its list is dropped. It is listed under "Not fixed, your call".
```

And its entry, in the section right after the body's decisions:

```md
## Not fixed, your call

Real review findings, judged not worth fixing in this PR (by <the model that judged>). Say which ones you want fixed.

1. **An edit saved while another device removes its list is dropped.** (Codex 2)
   - **Needs:** two devices, and the edit saved in the seconds between the removal there and the next sync here.
   - **Then:** the edit is lost without a notice. Its item was about to go with the list anyway.
   - **Fix:** the queue would keep the op until the server answers for the list: a new op state and a migration.
```

Write an entry so that {{OWNER}} can decide from it alone: the user's
side first, no file or function names. A finding that turns out to be a
class the self-check should have caught goes into `SELF-CHECK.md` in the
same PR.
