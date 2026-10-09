# Conventions: commits, branches, PRs

Use these defaults only where the project hasn't set its own (see "Conventions: whose rules win" in SKILL.md).

## Commit messages: Conventional Commits

```
<type>(<optional scope>)<optional !>: <subject>

<optional body: what and why, wrapped at ~72 columns>

<optional footers: Closes #12, Refs #9, BREAKING CHANGE: ..., Co-Authored-By: ...>
```

### Types

| Type | Use for | Release effect |
|---|---|---|
| `feat` | New capability visible to users of the project | minor |
| `fix` | Bug fix | patch |
| `docs` | Documentation only (README, comments, docs/) | none |
| `refactor` | Code change that neither fixes a bug nor adds a feature | none |
| `perf` | Performance improvement | patch |
| `test` | Adding or fixing tests only | none |
| `build` | Build system, dependencies, packaging | none |
| `ci` | CI configuration and scripts | none |
| `style` | Formatting/whitespace only, no behavior change | none |
| `chore` | Maintenance that fits nothing above (.gitignore, tooling config) | none |
| `revert` | Reverting a previous commit (`revert: feat(x): ...`) | depends |

Pick the type by the change's **effect**, not by the files touched. For a skills repo, a new or improved skill is `feat`, a wrong instruction corrected is `fix`, and wording-only cleanup is `docs`.

### Scope

Optional, lowercase, one noun naming the area changed: the module, package, or component (e.g. `feat(review-nvim): ...`, `fix(auth): ...`). Reuse the scopes already in history (the snapshot lists them). Omit the scope when the change is repo-wide or no natural scope exists. Don't invent a new scope per commit.

### Subject line

- Imperative mood: "add", "fix", "remove" (not "added" / "adds" / "adding"). Test: *"If applied, this commit will ___."*
- Lowercase after the colon, no trailing period. Aim for ≤ 50 characters, never more than 72.
- Specific: say **what** changed. ✗ `fix: bug` · ✗ `update files` · ✗ `wip` · ✓ `fix(parser): handle empty input without crashing`

### Body

Include one when the *why* isn't obvious from the subject: the motivation, the previous behavior, trade-offs, anything a future reader of `git log` or `git blame` would want. Don't narrate the diff line by line. Wrap at ~72 columns. Leave a blank line after the subject.

### Footers

- `Closes #12` / `Fixes #12`: closes the issue when merged into the default branch. `Refs #12` links without closing.
- `BREAKING CHANGE: <what breaks and how to migrate>`. Also add `!` before the colon: `feat(api)!: drop v1 endpoints`.
- Attribution trailers (`Co-Authored-By:`) when the environment or user specifies them.

### Examples

| Change | Message |
|---|---|
| Added a new reference file to a skill | `feat(review-nvim): add plugin-manager reference` |
| Corrected a wrong API in instructions | `fix(review-nvim): use vim.keymap.set in keymap example` |
| Typo fixes in README | `docs: fix typos in README` |
| Added .gitignore | `chore: add .gitignore` |
| Renamed internal functions, no behavior change | `refactor(cli): rename parse helpers for clarity` |
| Removed a config option users relied on | `feat(config)!: remove legacy "mode" option` + `BREAKING CHANGE:` footer |

## Commit granularity

- **One logical change per commit.** "Add feature X and fix unrelated bug Y" is two commits.
- A commit should make sense on its own. It shouldn't leave the project broken if avoidable, and its message should describe all of it.
- Mechanical changes (renames, formatting, dependency bumps) go in their own commits, separate from behavior changes, so reviews and reverts stay clean.
- On a feature branch that will be squash-merged, intermediate commits matter less, but still give them real messages. The branch history is the review trail.

## Branch names

`<type>/<short-kebab-description>`, using the same types as commits, plus the issue number when there is one:

- `feat/password-reset`, `feat/12-password-reset`
- `fix/null-pointer-on-login`
- `docs/install-guide`, `chore/add-gitignore`, `refactor/split-config-module`

Keep them short (2–5 words), lowercase, ASCII, and hyphenated. No personal names or dates unless the repo does that.

## Pull requests

**Title:** a Conventional Commit subject. With squash merge it *becomes* the commit on main.

**Body template** (use the repo's `.github/pull_request_template.md` instead if it exists):

```markdown
## Summary
<1–3 sentences: what this PR does and why>

## Changes
- <grouped list of notable changes, not a file list>

## Testing
<how it was verified: tests run, manual checks, or "not tested: <reason>">

## Notes
<optional: follow-ups, risks, screenshots, breaking changes>

Closes #<issue>   <!-- only if there is one -->
```

Keep it proportional. A one-line fix gets a one-line summary and can drop empty sections. If the environment specifies a PR attribution line, end the body with it.

**Squash commit on merge:** subject = PR title + ` (#<number>)`; body = a short summary (GitHub's default of concatenating every branch commit message is usually noise).
