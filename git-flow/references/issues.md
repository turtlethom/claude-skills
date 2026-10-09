# GitHub issues: tracking work

An **issue** is a tracked to-do: a bug, feature idea, or task, with a number (`#12`) that branches, commits, and PRs can reference. Issues make the repo's development trackable: why a change was made, what's still open, what's done.

## Reading (no approval needed)

```bash
gh issue list                         # open issues
gh issue list --label bug --state all
gh issue view 12 --comments
gh label list
```

## Creating (write step)

```bash
gh issue create --title "<short, specific title>" --label <label> --body-file - <<'EOF'
## Problem / goal
<what's wrong or what's wanted, and why it matters>

## Acceptance criteria
- [ ] <observable condition that means "done">

## Notes
<context, links, ideas for approach>
EOF
```

- Title: plain language, specific ("Reset password email never arrives"), not a commit-style prefix.
- Use only labels that exist (`gh label list`). Creating new labels is its own write step (`gh label create`).
- Use the repo's issue templates (`.github/ISSUE_TEMPLATE/`) if present.
- When the user describes several pieces of future work, offer to file them as separate issues. One issue per independently-shippable unit.

## Linking work to issues

- **Branch:** `feat/12-password-reset`. Or let GitHub create and link it: `gh issue develop 12 --name feat/12-password-reset --base main --checkout`. Only with a clean working tree, since it checks out the new branch.
- **Commits:** `Refs #12` in the footer mentions the issue without closing it.
- **PR body:** `Closes #12` (also `Fixes` / `Resolves`). The issue closes automatically when the PR merges **into the default branch**. Use one keyword per issue: `Closes #12, closes #14`.

## Updating and closing

```bash
gh issue comment 12 --body "<progress note>"
gh issue edit 12 --add-label "in progress"
gh issue close 12 --reason completed --comment "Done in #15"
gh issue close 12 --reason "not planned" --comment "<why>"
```

Prefer letting a merged PR close the issue via `Closes #N`. Manual closing is for issues resolved without a PR, or abandoned ones.

## Suggesting issues proactively

During git-flow work, if you notice a TODO, a known bug, or follow-up work the user mentions but isn't doing now, offer once: "Want me to file that as an issue so it doesn't get lost?" Don't nag.
