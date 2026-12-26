# Combos

One file per combination of targets, named with the ids joined by `+` in
alphabetical order (`electron+expo.md`). A combo file holds only what
exists because the targets are combined: the shared package layout, which
code may cross between the apps, how one PR is tested on both.

A combo file uses the same sections as a module (Decide, Baseline, Deeper,
Lessons). Its frontmatter lists the targets that must all be present:

```yaml
---
id: electron+expo
all-of: [electron, expo]
---
```

No combo has a file yet.
