# Targets

One file per target, named by its id from [start.md](../start.md)
(`expo.md`, `swift-macos.md`). A target file holds only what is specific to
that target: its toolchain, its release path, its test setup. Anything two
targets share is a [module](../modules/) with both in `applies-to`.

A target file uses the same sections as a module (Decide, Baseline, Deeper,
Lessons) and the frontmatter `id` only.

No target has a file yet. Add one when the first target-specific item
comes up.
