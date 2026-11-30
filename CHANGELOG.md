# Changelog

What changed in agd-action. The next version's changes are collected here; each released version's notes are on its GitHub release.

Version numbers follow agd's: a new agd patch release makes a patch release of the action, a minor one a minor release. A new agd major version, or a renamed or removed input or output, makes a major release.

## 1.0.2 (2026-11-30)

- Runs [agd 0.5.3](https://github.com/Zejnilovic/agd/releases/tag/v0.5.3).

## 1.0.1 (2026-11-16)

- The first update in a project with no open update pull request no longer fails at `gh pr edit null`: the action opens the pull request.

## 1.0.0 (2026-11-16)

- The first release. `uses: Zejnilovic/agd-action@v1` runs `agd update` with the agd release it pins and opens or updates a pull request from `agd-update`, committed through GitHub's API so the commit is signed. Inputs `mode`, `branch` and `token`; outputs `due`, `pr-number` and `pr-url`. It replaces the workflow that agd's [automatic-updates guide](https://zejnilovic.github.io/agd/guides/automatic-updates/) had you copy.
