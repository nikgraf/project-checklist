# Templates

Files a module tells you to copy into a project, in one folder per module
id (`templates/code-review/pr-reviewer.md`).

- What the project must fill in is marked `{{NAME}}`. Each folder's README
  lists its placeholders, where each file goes and what to check before
  first use.
- Text in `<angle brackets>` is not a placeholder: it stays in the copied
  file for whoever uses it later.
- A module links to its templates from the checklist item that uses them.
  Where no template exists, the module links to the file in the project
  the practice came from, to adapt by hand.

## Folders

- [code-review/](code-review/README.md): the reviewer agent, the review
  script, the `ship-pr` skill and the PR template.
