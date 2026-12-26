---
id: react-tla
applies-to: [web-app, expo, electron]
requires: [ui-framework=react]
---

# react-tla

Check stateful React hooks and components with a bounded TLA+ model and a
replay of the real code against it, using
[`@0no-co/react-tla`](https://github.com/kitten/react-tla). A unit test
checks one order of events somebody thought of. This tries every order up
to a stated size: the answer that lands after Undo, the second press while
the first is out, the unmount in between.

## Decide

- `hook-check`: when is a check owed? Options: `every-pr` (each PR that
  adds or changes a hook, a component's state, refs or effects, or async
  UI logic), `on-demand`. Default: `every-pr`.

## Baseline

- [ ] A `verify-hook` skill in the project describes the method. Adapt
      [calendar's](https://github.com/nikgraf/calendar/blob/main/.agents/skills/verify-hook/SKILL.md)
      and its `example/` folder.
- [ ] The library, the model and the replay stay outside the repo: a model
      goes stale with the next change to the code. What stays in the repo
      is a regression test for each bug found.
- [ ] The check covers the whole hook a change sits in, not only the
      changed lines.
- [ ] Each property is shown to fail: a fault, switched on by a constant,
      breaks it and no other. A property that never failed has shown
      nothing.
- [ ] The real hook is run against the model, not only the model against
      itself.
- [ ] Results are reported as "checked at bounds", with the bounds. Never
      "proven" or "correct" alone.
- [ ] Every run has a memory cap and one checker runs at a time. Java is
      installed for the checker.

## Deeper

- [ ] With `hook-check=every-pr`: the PR body has a `## Hook check`
      section, and a change with nothing to reorder (copy, layout) says
      why there is no check.
- [ ] The PR check from [code review](code-review.md) fails a ready PR
      that changed React code without that section.

## Lessons

- 2026-12-23, calendar: on the first 20 hooks and components checked, 18
  had at least a small bug, most of them rare.
  [verify-hook skill](https://github.com/nikgraf/calendar/blob/main/.agents/skills/verify-hook/SKILL.md).
- 2026-12, calendar: an unbounded model takes the machine down. A run that
  does not finish in minutes has bounds that are too large or a counter
  without an end.
