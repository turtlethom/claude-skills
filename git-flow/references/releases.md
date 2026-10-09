# Releases, version tags, and changelogs

A **release** marks a specific commit on main as a named version (`v1.2.0`), so users and future-you can refer to, download, or roll back to it. In Git it's an annotated **tag**. On GitHub, a **Release** adds notes and optional files on top of the tag.

## Choosing the version: Semantic Versioning

`vMAJOR.MINOR.PATCH`. Derive the bump from the Conventional Commits since the last tag:

```bash
last=$(git describe --tags --abbrev=0 2>/dev/null)    # empty means first release
git log --no-merges --format='%s' ${last:+$last..}HEAD
```

| Commits since last tag contain | Bump | Example |
|---|---|---|
| `BREAKING CHANGE:` footer or `type!:` | MAJOR | 1.4.2 → 2.0.0 |
| any `feat` | MINOR | 1.4.2 → 1.5.0 |
| only `fix` / `perf` | PATCH | 1.4.2 → 1.4.3 |
| only docs/chore/ci/test/refactor | usually no release needed; ask | n/a |

- **Before 1.0.0** the project is considered unstable: breaking changes bump MINOR (0.3.0 → 0.4.0), features bump MINOR or PATCH. Suggest `v1.0.0` only when the user considers it stable.
- **First release:** suggest `v0.1.0` (or `v1.0.0` if it's already in real use). Let the user decide.
- Pre-releases: `v2.0.0-rc.1`, `v2.0.0-beta.2`.
- If the repo already uses a different scheme (calendar versions, no `v` prefix), follow it.

Show the user the commit list, your proposed bump, and the reasoning in the approval step.

## Release notes

Group the commits by type, drop noise (`chore`, `ci`, `style`, `test` unless relevant), and write for **users of the project**, not for its developers:

```markdown
## v1.5.0 (2026-10-09)

### ⚠ Breaking changes
- api: v1 endpoints removed. Migrate to /v2 (#41)

### Features
- auth: password reset via email (#38)

### Fixes
- parser: no longer crashes on empty input (#40)
```

Pull PR numbers from squash-commit subjects (`(#38)`). If the repo keeps a `CHANGELOG.md`, prepend the new section in a `docs: update changelog for vX.Y.Z` commit (normal branch + PR flow, or directly on main if that's the repo's convention) **before** tagging, so the tag includes it.

## Steps (each a write step with approval)

1. **Be on an up-to-date main with a clean tree:** `git switch main && git pull --ff-only`. Check that CI on main is green (`gh run list --branch main --limit 3`).
2. **Bump version files, if the project has them** (`package.json`, `pyproject.toml`, `Cargo.toml`, `__version__`...): commit as `chore(release): vX.Y.Z` (via PR if main is protected).
3. **Create an annotated tag** on that commit:
   ```bash
   git tag -a vX.Y.Z -m "vX.Y.Z"
   ```
4. **Push the tag:** `git push origin vX.Y.Z`. Pushing the tag is the point of no return: others may fetch it immediately.
5. **Create the GitHub Release:**
   ```bash
   gh release create vX.Y.Z --title "vX.Y.Z" --notes-file - <<'EOF'
   <release notes>
   EOF
   ```
   Add `--prerelease` for `-rc`/`-beta` versions. `--generate-notes` lets GitHub draft notes from PR titles. That works well with squash-merged conventional PR titles, but review its output.

## Fixing a release mistake

- Tag on the wrong commit, **not yet pushed**: `git tag -d vX.Y.Z` and re-create.
- **Already pushed:** don't move or reuse the tag; others may have it cached. Publish a new patch version instead. Deleting a published tag (`git push origin :refs/tags/vX.Y.Z`) is destructive. Only do it if the user insists and understands this, and only immediately after publishing.

## Automation (offer, don't impose)

If the user wants releases automated later, mention `release-please` or `semantic-release` (GitHub Actions that do all of the above from Conventional Commits). Set one up only on request: it's repo-setup work and goes through a normal PR.
