One short sentence in plain words on what this PR does.

## What changes for the user

- **The change as the user meets it.** What they now see or can do. What happened before.

<!--
Name each platform when they behave differently. A UI change shows it
here, one screenshot per platform it touches; a before/after pair when an
existing screen changes. A platform that can't be captured says so:
"No <platform> screenshot: <why>."
A change with nothing visible keeps this section and says so in one line:
"Nothing visible: <what changes underneath>."
-->

## Try it

**<Platform>:** how to get this branch running.

1. One step per line, in the words on the screen. What must be there first (an account, some data) is step 1.
2. **You should see:** what tells you it works. On `main`: what you saw there instead.

<!--
One list per platform the change reaches. A change with nothing to try by
hand (docs, CI, a test, a refactor) keeps this section and says so in one
line: "Nothing to try: <why>."
-->

## Decisions

- **The decision.** Why. Rejected: the alternative, and why not.
- **Left as they are:** what this PR leaves open.

## Not fixed, your call

Real review findings, judged not worth fixing in this PR (by the model that judged). Say which ones you want fixed.

1. **What goes wrong, as the user meets it.** (Codex 2)
   - **Needs:** what has to happen first, and how rare that is.
   - **Then:** what the user sees or loses, and whether it repairs itself.
   - **Fix:** what it would take, and why that is not worth it here.

<!--
Only when a review finding is real and was left unfixed
(.agents/skills/ship-pr/REVIEW.md → Weighing a finding): one numbered
entry per finding, citing its reviewer and number. Delete the whole
section when every real finding was fixed.
-->

## Tests

<details>
<summary>One line on what ran and that it is green.</summary>

- **Unit:** the new and changed tests, and what each proves.
- **End to end:** specs added or changed; what ran locally, on which build.
- **Gate:** `{{GATE}}`, green on the final code.

</details>

## After review (<Claude model>, <effort>)

**Round 1** found …

1. **Fixed** in `<sha>`: what went wrong and for whom. What the fix does.

## After review (Codex, <model>, <effort>)

**Round 1** found …

1. **Fixed** in `<sha>`: what went wrong and for whom. What the fix does.
2. **Not fixed**: what goes wrong. It is listed under "Not fixed, your call".
3. **Not a bug**: what the reviewer said, and why it does not hold.

<!--
Every finding is one numbered line that starts with its outcome: Fixed,
Not fixed or Not a bug. The numbers count on through a section's rounds.
A round with nothing to report is one line: "**Round 2** found nothing."
A note is a plain paragraph, and a finding reported twice keeps its first
line only (.agents/skills/ship-pr/REVIEW.md → Recording a round).
-->
