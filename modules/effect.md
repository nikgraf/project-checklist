---
id: effect
applies-to: [web-app, expo, electron, backend]
---

# Effect

TypeScript code is written with [Effect](https://effect.website) by
default: services and layers for everything that does I/O, Schema at the
boundaries, typed errors instead of exceptions.

## Decide

- `effect`: use Effect as the base of the TypeScript code? Options: `yes`,
  `no`. Default: `yes`. With `no`, record the reason in the project's
  checklist and skip the rest of this module.

## Baseline

- [ ] Effects stay composable until the execution boundary. Only the entry
      point of an app, a handler or a test runs them.
- [ ] Third-party Promises are wrapped once, at the adapter. No Effect is
      run as a Promise to be wrapped back into an Effect.
- [ ] I/O, orchestration and validation go through Effect services and
      layers. Calculations are plain TypeScript functions.
- [ ] Shared code does not throw. Failures are typed errors in the Effect.
- [ ] Data that enters the program (network, storage, IPC, user input) is
      decoded with Schema. No `any`, no narrowing casts, no non-null
      assertions in source.
- [ ] Every case of a union is handled.
- [ ] These rules are in the project's `AGENTS.md` under its hard rules.

## Deeper

- [ ] The Effect language service runs in the editor and in the type check
      of the gate, with one config for both.
- [ ] A notes file for what is specific to the Effect version in use
      (scopes, transactions, imports a bundler needs), linked from
      `AGENTS.md`.
- [ ] Lint rules are set in the config file, never as CLI flags, so the
      editor, the gate and CI agree.

## Lessons

- 2026-12, calendar: runs on Effect v4 with `@effect/tsgo` for the type
  check. The rules above are its hard rules for TypeScript and Effect.
  [AGENTS.md](https://github.com/nikgraf/calendar/blob/main/AGENTS.md),
  [Effect v4 notes](https://github.com/nikgraf/calendar/blob/main/docs/effect-v4-notes.md).
