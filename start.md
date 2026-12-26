# Start here

The root of the checklist. Answer the three questions, then follow the tree
to the modules that apply. [AGENTS.md](AGENTS.md) says how an agent runs this
as a questionnaire and what it writes into the project.

## 1. New or existing project?

- `new`: go through the modules in tree order and set each one up.
- `existing`: compare each module against what the project already has and
  list only the gaps.

## 2. Which targets?

Pick every target the project ships. Targets combine: a Mac and iPhone app
over a shared core is `electron` plus `expo`.

| Id            | Target                                     |
| ------------- | ------------------------------------------ |
| `static-site` | Static website                             |
| `web-app`     | Web app                                    |
| `expo`        | Expo app (iOS, Android)                    |
| `swift-ios`   | Swift app for iOS                          |
| `swift-macos` | Swift app for macOS                        |
| `electron`    | Electron app                               |
| `backend`     | Backend (API, workers, jobs)               |

Target-specific items go in [targets/](targets/README.md), items that only
exist for a combination in [combos/](combos/README.md).

## 3. How deep?

Each module has a **Baseline** (do this whenever the module applies) and a
**Deeper** list (adopt per item when the project is worth it). Ask once per
module, not once per item: `baseline` or `baseline + deeper`.

## The tree

A module applies when the project has one of its targets and its `requires`
answers match. Indented modules are unlocked by an answer in their parent.

- Every target
  - [Agent setup](modules/agent-setup.md)
  - [Code review](modules/code-review.md)
- JavaScript targets: `static-site`, `web-app`, `expo`, `electron`, `backend`
  - [Package manager](modules/package-manager.md): bun, or pnpm as the
    second choice. Its supply-chain settings come before the first
    dependency.
- TypeScript targets: `web-app`, `expo`, `electron`, `backend`
  - [Effect](modules/effect.md)
  - [TLA-ts](modules/tla-ts.md)
- UI targets: `web-app`, `expo`, `electron`
  - [UI framework](modules/ui-framework.md): Effect UI or React. `expo` forces React.
    - [react-tla](modules/react-tla.md), when `ui-framework=react`

The frontmatter of each module is the source for this tree. Change both in
the same commit.
