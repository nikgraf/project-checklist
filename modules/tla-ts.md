---
id: tla-ts
applies-to: [web-app, expo, electron, backend]
---

# TLA-ts

Check TypeScript logic that has state and ordering (queues, sync, retries,
protocols between processes) with a bounded TLA+ model, using
[`tla-ts`](https://github.com/aidenybai/tla-ts), a TLA+ model checker
written in TypeScript. The counterpart of [react-tla](react-tla.md) for
code outside React.

TODO: no project has adopted this yet. The items below carry over the
method from react-tla; replace them with what the first project learns.

## Decide

- `tla-ts`: does the project have logic where the order of events
  matters, outside React? Options: `yes`, `not-yet`. With `not-yet`, list
  the module under Skipped and ask again when a queue, a sync engine or a
  multi-step protocol appears.

## Baseline

- [ ] The project's `AGENTS.md` names which code gets a model (for
      example: the op queue, the sync engine).
- [ ] Each property is shown to fail with a fault switched on by a
      constant.
- [ ] Results are reported as "checked at bounds", with the bounds.
- [ ] A regression test for each bug found stays in the repo, in plain
      TypeScript.

## Deeper

- [ ] TODO: whether models live in the repo or outside it, and how a
      model is kept in step with the code.

## Lessons

None yet.
