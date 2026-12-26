# Self-check

The bug classes review rounds kept finding here, as questions to answer
from your own diff (`git diff origin/main...HEAD`). Skip a group the diff
doesn't touch. Run it before the first review round, and again on each
round's fix commit: a fix brings in the next round's bug often enough,
and the same bug often sits in a sibling path of one already fixed.

A class this list misses that a round finds goes in here, in the PR that
found it. Add a section per area of the project as rounds find classes
there, and cite the PR after each question.

## Words that must match the code

- For every comment, doc line, commit message and PR-body sentence the
  diff touches or makes stale: does the code now do exactly that? A
  renamed thing still named the old way in captions, fallbacks or the
  README; a version or a guarantee no check proves.
- Copy that promises something (a privacy text, the website, settings
  text): which code proves each sentence?

## Tests

- Revert the non-test part of the change: does this exact assertion fail?
- Which branch, ordering or failure path did you add that no test fails
  without? Name the test for each.
- Two guards over one outcome (a filter inside a query, and a check of
  what comes back): a test that reads only the outcome passes with
  either one gone. Test each through what only it changes.
- An equality assertion on an error object: does it pass when only the
  messages differ? Assert the message and the other fields one by one.
- Does the test rely on a fake behaving like the real thing? Does the
  fake?
- A test or a walkthrough that shows a value being chosen: is it another
  one than the default the screen opens with?
- Does a seed or an assertion depend on UTC versus local time, "today", a
  weekday or the order of timestamps a millisecond apart?
- If an end-to-end test dies at any step and is retried, does the rerun
  start clean, and does the teardown still run after a hang?
