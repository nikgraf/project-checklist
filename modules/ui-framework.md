---
id: ui-framework
applies-to: [web-app, expo, electron]
---

# UI framework

Which library renders the interface: Effect UI or React. The choice
decides which other modules apply.

## Decide

- `ui-framework`: `effect-ui` or `react`?
  - Forced to `react` when the project has the `expo` target. Effect UI
    does not run there. Do not ask; record "forced by expo".
  - A project that combines `expo` with `web-app` or `electron` uses
    `react` for all of them, so the apps can share hooks and state.
  - Otherwise ask. TODO: no default recorded yet.

## Baseline

- [ ] The choice and its reason are in the project's `AGENTS.md`.

With `ui-framework=react`:

- [ ] `useState` holds one independent value. Modes are a union with a
      `kind` field. No pairs of busy and error flags.
- [ ] Logic with three or more event types, or logic worth testing, is a
      pure reducer beside the hook. The test covers the reducer, not the
      hook.
- [ ] Effects are kept for what lives outside React. The next step after a
      change is taken in the handler or reducer that made the change.
- [ ] Refs are never written during render.
- [ ] Go on to [react-tla](react-tla.md).

With `ui-framework=effect-ui`:

- [ ] TODO: no items yet. Missing: the package and its docs link, and the
      first project's rules.

## Deeper

- [ ] React: a lint rule refuses `useEffect` outside an allow-list of
      files, and the list only gets shorter.

## Lessons

- 2026-12, calendar: an Electron app and an Expo app, both React, share
  one `app-state` package of hooks and editor models. The React rules
  above are its hard rules for UI.
  [AGENTS.md](https://github.com/nikgraf/calendar/blob/main/AGENTS.md).
