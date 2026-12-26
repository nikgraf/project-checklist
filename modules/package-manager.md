---
id: package-manager
applies-to: [static-site, web-app, expo, electron, backend]
---

# Package manager

Which tool installs the JavaScript dependencies, and the settings that
keep a freshly published or tampered package out of the project. The
settings matter more than the choice: set them before the first
dependency is added.

## Decide

- `package-manager`: `bun` or `pnpm`? Default: `bun`. `pnpm` is the
  second choice, taken when something the project needs does not work
  with bun. Record what did not work.
  - With the `expo` target: `bun`, as long as the check under Baseline
    passes. Expo documents Bun for installs, EAS builds and monorepos
    ([Using Bun](https://docs.expo.dev/guides/using-bun/)), but no project
    recorded here has shipped an Expo app on it yet. If the check fails,
    use `pnpm` for the whole repo.
  - An existing project keeps the package manager it has.

## Baseline

- [ ] **Important:** a minimum release age of at least 2 days is set, so
      a version published minutes ago cannot be installed.
- [ ] **Important:** with pnpm, `trustPolicy` is `no-downgrade`, so a
      package whose new version has weaker publishing evidence than its
      earlier ones fails the install, and `blockExoticSubdeps` is on. Bun
      has no such setting in its docs as of 2026-12-26. TODO: check again
      when adopting, and turn it on if it exists by then.
- [ ] **Important:** excludes from the two settings above are allowed
      where they make sense, and only there. Each one names a package,
      pins the version where it can, and has a comment saying why.
      Reasons that count: a package the owner publishes and needs at
      once, a security fix that cannot wait out the age (remove the
      exclude once it has), an old transitive pin from before its package
      had provenance, which reads as a trust downgrade without being one.
- [ ] Dependency install scripts stay off, which is the default of both.
      A package that needs its script is allowed by name, with the reason:
      `trustedDependencies` in `package.json` for bun (setting it replaces
      bun's built-in list), `allowBuilds` in `pnpm-workspace.yaml` for
      pnpm.
- [ ] One lockfile is committed, and CI installs from it without changing
      it: `bun ci`, or `pnpm install --frozen-lockfile`.
- [ ] The project's `AGENTS.md` names the package manager, and says that
      an exclude or an allowed install script needs the owner's yes.

With the `expo` target and `package-manager=bun`:

- [ ] The check: a development build and an EAS build both pass with bun
      before anything else is built on it.
- [ ] The repo holds bun's lockfile and no other. EAS Build picks the
      package manager by the lockfile it finds.
- [ ] `eas.json` pins the bun version the machines use, per build profile.
- [ ] Node.js LTS is installed too: `bun create expo` and
      `bun expo prebuild` still need it.
- [ ] With `patchedDependencies` and the `fingerprint` runtime version
      policy: `.fingerprintignore` holds `**/node_modules/**/.bun-tag-*`.

### The settings

bun, in `bunfig.toml`:

```toml
[install]
minimumReleaseAge = 172800 # seconds: 2 days
# Every exclude with its reason.
minimumReleaseAgeExcludes = ["name", "name@1.2.3"]
```

pnpm, in `pnpm-workspace.yaml`:

```yaml
minimumReleaseAge: 2880 # minutes: 2 days
trustPolicy: no-downgrade
blockExoticSubdeps: true
# Every exclude with its reason.
minimumReleaseAgeExclude:
  - name@1.2.3
trustPolicyExclude:
  - name@1.2.3
```

## Deeper

- [ ] bun: a security scanner under `[install.security]` in `bunfig.toml`.
- [ ] pnpm: versions shared across workspace packages live in the
      `catalog` of `pnpm-workspace.yaml`.

## Lessons

- 2026-12, calendar: runs on pnpm with a 2-day release age,
  `trustPolicy: no-downgrade` and `blockExoticSubdeps`. Its two trust
  excludes are old transitive pins, each with the version and a comment
  to audit them when bumped. Every install script it refuses has a line
  saying what the script would have done.
  [pnpm-workspace.yaml](https://github.com/nikgraf/calendar/blob/main/pnpm-workspace.yaml).
- 2026-12, calendar: an Expo app in a pnpm monorepo, with
  `nodeLinker: hoisted`. Expo supports isolated installs from SDK 54, but
  says some React Native libraries still break with them.
  [Work with monorepos](https://docs.expo.dev/guides/monorepos/).
- 2026-12-26, from the docs: bun takes the age in seconds, pnpm in
  minutes. [bun install](https://bun.com/docs/pm/cli/install),
  [pnpm supply chain security](https://pnpm.io/supply-chain-security).
