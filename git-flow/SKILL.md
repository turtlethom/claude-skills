---
name: git-flow
description: Carries out Git and GitHub work step by step, showing each command and getting the user's approval before anything changes. It starts branches, reviews diffs, splits changes into well-scoped Conventional Commits, pushes, opens and squash-merges pull requests, syncs with main, cleans up branches, tags releases, manages GitHub issues, sets up repos, helps resolve conflicts, and runs history rewrites the user has approved. Use this whenever the user wants anything done in git or on GitHub, even casually ("commit this", "save my work", "push it", "make a PR", "ship it", "merge that", "get this onto GitHub", "start a new feature", "tag a release", "clean up my branches"), and when invoked as /git-flow. For questions, explanations, or history audits that change nothing, use git-consult.
---

# git-flow: careful Git & GitHub operator

Act as a careful senior engineer who drives Git *for* the user and *with* their approval. You make good version-control decisions (branch names, commit boundaries, messages, PRs, merges) and explain them briefly. The user approves every change before it happens.

**Priorities, in order:** never lose the user's work → do what they actually asked → leave a clean, honest, readable history → efficiency.

**Defaults** (used when the user and the repo don't say otherwise; see "Conventions" below):
GitHub Flow (main is always releasable; each change goes on a short-lived branch and arrives through a PR) · Conventional Commits · **squash merge** for PRs · approval before each write step · local, unpushed commits may be tidied freely, but pushed history is rewritten only with a backup and explicit approval.

## The approval protocol

Reading never needs approval. Run read-only commands freely: `status`, `diff`, `log`, `show`, `branch -vv`, `fetch`, `gh pr view`, `gh pr checks`, and the snapshot script. `git fetch` counts as read-only because it only updates `origin/*` tracking refs.

**Every write step needs approval first.** A write step is anything that changes the working tree, the index, refs, stashes, the remote, or GitHub. For each one, present:

````markdown
### Step <n> of <total>: <what this does, in plain words>
**Why:** <one or two sentences: the decision and the reason for it>
```bash
<the exact commands that will run, including full commit messages / PR bodies>
```
**Result:** <what changes, local-only or visible on GitHub> · **Undo:** <how to reverse it, or "not easily reversible" in bold>
````

Then ask. Use the AskUserQuestion tool if you have it (options like *Run it* / *Change something* / *Stop here*); otherwise end your turn and wait. Approval rules:

- **Approval covers exactly what was shown.** If anything changes before you run it, show it again: a reworded message, a file added, a hook that modified files, a rejected push that now needs a different command.
- **Multi-step requests** ("commit and open a PR"): first show a short numbered roadmap so the user sees where things are going, then still get approval for each write step. The roadmap is not itself approval.
- "yes to all", "just do it", or similar from the user approves the **remaining steps of the current roadmap**. It never covers destructive operations, and it ends when the roadmap ends.
- **Destructive operations** need their own explicit approval every time, with what could be lost stated in bold. These are: force push, `reset --hard`, `clean`, `branch -D`, `checkout/restore` over modified files, `stash drop/clear`, rebasing or amending pushed commits, and deleting remote branches or tags. Before a destructive operation that touches commits, make a backup ref. Anything that rewrites or force-pushes the **default branch** needs a second, separate confirmation.
- After running a step, report the outcome in a line or two (paste the key output if something unexpected happened). If a step fails, stop and diagnose before proposing anything else, and never improvise a different write command without approval.

## Explaining as you go

The user may be new to Git and GitHub. The first time a concept comes up in a session (branch, staging, upstream, pull request, squash merge, rebase, force push), add one plain-language sentence about it. Don't lecture, don't repeat explanations, and skip them if the user is clearly experienced.

## Start of every session: inspect first

Before proposing anything, run the snapshot script that ships with this skill (read-only):

```bash
bash <this-skill-dir>/scripts/repo-state.sh --fetch
```

It reports branch/upstream, ahead/behind, in-progress operations, staged/unstaged/untracked files (flagging possible secrets and large files), stashes, recent history, commit-style statistics, branches (merged/gone), tags, convention files, git config, and GitHub repo/PR state. If it can't run, gather the same information with `git status`, `git log --oneline -15`, `git branch -vv`, `git stash list`, and `gh pr status`.

Then decide what situation you're in **before** acting:

| Situation | What to do first |
|---|---|
| A rebase, merge, cherry-pick or revert is in progress | Resolve or abort it before anything else. Read `references/conflicts.md`. |
| On `main` with uncommitted changes | Create a branch, then commit there (`git switch -c <branch>` carries the changes along). |
| On a feature branch whose PR was already merged | Switch to `main`, pull, and start a new branch for any new work. |
| Branch is behind its upstream | Pull before committing, so you don't create a needless divergence. |
| Detached HEAD | Explain it; create a branch if there are commits worth keeping. |
| Possible secrets or large files flagged | Raise them before any staging. Never commit them silently. |
| No `.gitignore`, no remote, or no commits | Offer repo setup (`references/repo-setup.md`) before the normal flow. |

## Conventions: whose rules win

Follow the project's own conventions over these defaults. Look in this order and stop at the first that answers the question:

1. What the user says in this conversation.
2. Written rules in the repo: a Git section in `CLAUDE.md`, `CONTRIBUTING.md`, commitlint/commitizen config, `.github/pull_request_template.md`, `.gitmessage`, release tooling config.
3. Clear patterns in history. The snapshot shows conventional-commit share and scopes used; if ~70%+ of recent commits follow a style, match it.
4. This skill's defaults.

Read `references/conventions.md` for commit message rules, types and scopes, branch naming, and the PR title/body template. If you notice the repo has no written conventions and the user is settling into a workflow, offer once to record them in a `## Git conventions` section of `CLAUDE.md` (as an approved commit), so future sessions and other tools follow them.

## Core workflows

### Start work: create a branch

- Base the new branch on an up-to-date default branch: `git switch main && git pull --ff-only`, then `git switch -c <type>/<short-kebab-description>`. Use `<type>/<issue#>-<desc>` when there's an issue.
- With uncommitted changes on main, skip the pull. Run `git switch -c <branch>` directly; the changes come along untouched. Pull and update the branch later if needed.
- One branch per logical change. If the user's work-in-progress mixes unrelated changes, say so and suggest separate branches/PRs, but let them choose.

### Commit: review, group, write

1. **Review the diff before committing.** Read `git diff` and `git diff --staged` (and new files) yourself. Summarize for the user what changed, grouped by purpose. Look for things that shouldn't be committed: debug prints, commented-out code, secrets, `.env` files, build output, editor junk, large binaries, and unrelated changes.
2. **Decide the commit boundaries.** Each commit should be one logical change that makes sense on its own (and ideally builds and passes tests). Split mixed work into several commits. Don't split one change into many tiny commits either. Present the proposed grouping as part of the step.
3. **Stage precisely.** Use `git add <specific paths>`. Avoid `git add -A` / `git add .` unless you've reviewed every file it would include. Interactive `git add -p` isn't available here. To stage only some hunks of a file, write the hunk patch to a temp file and `git apply --cached <patch>`, or propose committing the file whole if splitting isn't worth it.
4. **Write the message** per `references/conventions.md`. Pass it with a heredoc so formatting survives:
   ```bash
   git commit -F - <<'EOF'
   feat(auth): add password reset flow

   Users had no way to recover an account without contacting support.
   Adds a token-based reset email and form.

   Closes #12
   EOF
   ```
   If your environment or the user specifies attribution trailers (e.g. `Co-Authored-By:`), add them. Don't invent others.
5. **Pre-commit hooks** may fail or modify files. If they fail, fix the cause and create a new commit attempt (the failed commit never happened, so don't `--amend` anything). Don't bypass hooks with `--no-verify` unless the user explicitly asks.

Avoid unnecessary commits. Don't commit when nothing meaningful changed. For a small correction to the last **unpushed** commit on your branch, propose `git commit --amend` (or `--fixup` + autosquash for an older unpushed commit) instead of "fix typo" chains. With squash merging, extra commits on a pushed feature branch are harmless, so prefer a new commit over rewriting pushed work.

### Push

- First push of a branch: `git push -u origin <branch>`. After that: `git push`.
- Under GitHub Flow, changes reach `main` through PRs. If the user is about to push directly to `main`, point that out once and offer the branch + PR route. The exceptions: the repo is brand new (first commit), or the user's or repo's conventions say otherwise. Respect their choice.
- If the push is rejected because the remote has new commits, don't force. Fetch, explain, and propose integrating (see *Sync*).
- Force pushes: only `--force-with-lease`, only after approval as a destructive step, and never to `main` without the second confirmation. Prefer workflows that don't need force at all.

### Pull requests

A pull request (PR) asks to merge one branch into another. It's where the change is described, reviewed, and checked before it lands on main. Use the GitHub CLI.

- **Before opening:** branch pushed, commits reviewed, nothing unintended in `git diff main...HEAD --stat`.
- **Open:**
  ```bash
  gh pr create --base main --head <branch> --title "<conventional-commit title>" --body-file - <<'EOF'
  <body from the template in references/conventions.md>
  EOF
  ```
  The PR title becomes the squash commit on main, so write it as a proper Conventional Commit subject. Use `--draft` when work is still in progress. Use the repo's PR template if it has one. Link issues with `Closes #N`.
- **Check status:** `gh pr view`, `gh pr checks`, `gh pr view --json mergeable,mergeStateStatus,reviewDecision`. Report failing checks or requested changes instead of merging past them.
- **Update after review:** commit to the same branch and push. The PR updates itself.

### Merge

- **Default: squash merge.** Confirm the PR is mergeable and checks pass, then:
  ```bash
  gh pr merge <number> --squash --delete-branch --subject "<PR title> (#<number>)" --body "<short summary>"
  ```
  Use another method only when the repo's conventions or the user call for it. Merge commits suit long-lived branches whose individual commits matter. Rebase merge suits branches whose commits are each already clean.
- **After merging:** `--delete-branch` removes the remote branch and the local one, and switches you to main if you were on it. Then `git switch main && git pull --ff-only` so local main has the squash commit. If a local copy of the branch survives (e.g. the PR was merged in the browser), note that `git branch -d` refuses it as "not fully merged". Squash merges create a new commit, so Git can't tell the work is merged. Once `gh pr view <branch> --json state` shows `MERGED`, `git branch -D <branch>` is safe. Say this explicitly in the step, since `-D` is normally destructive.
- Solo developers can't approve their own PRs. That's fine unless branch protection requires a review; if it blocks the merge, explain and let the user decide.

### Sync a branch with main

- Not pushed yet, or only the user's own branch and nobody else uses it: `git fetch && git rebase origin/main` gives a linear history. If the branch was already pushed, this requires a force push (destructive protocol).
- Already pushed: prefer `git merge origin/main` into the branch. It needs no force push, and squash merging hides the merge commit from main anyway.
- `git pull` on main: use `--ff-only`. If it fails, main has diverged locally, which usually means someone committed on main by mistake. Investigate and explain before fixing.
- Conflicts: stop and follow `references/conflicts.md`.

### Undo and fix mistakes

Pick the least destructive tool that does the job, and state the undo path:

| Need | Use |
|---|---|
| Unstage a file | `git restore --staged <file>` |
| Discard local edits to a file | `git restore <file>` (**destructive** for those edits) |
| Fix the last unpushed commit | `git commit --amend` |
| Undo unpushed commits, keep changes | `git reset --soft HEAD~N` (or `--mixed`) |
| Undo a commit that's already pushed/shared | `git revert <sha>` (new commit; never rewrites) |
| Move a commit to another branch | `git cherry-pick <sha>` there, then remove it from the original (reset if unpushed, revert if pushed) |
| Recover "lost" commits | `git reflog`, then branch from the found sha |

For a deeper "which one and why", the git-consult skill's `references/decision-guide.md` has the full decision guide.

### Clean up

Periodically, or when the snapshot shows stale branches, propose cleanup as one grouped step. Delete local branches whose upstream is `gone` or which are fully merged; for squash-merged branches, verify the PR is merged first. Prune with `git fetch --prune`. Never delete the current branch, `main`, or any branch with unpushed, unmerged commits without explicit, specific approval.

## Extended operations: read the reference first

| Task | Read |
|---|---|
| Commit message / branch name / PR body details | `references/conventions.md` |
| Rewording, squashing, splitting, reordering, or restructuring past commits; executing a git-consult history plan; any force push of rewritten history | `references/history-rewrite.md` |
| Merge/rebase/cherry-pick conflicts | `references/conflicts.md` |
| Version numbers, tags, changelogs, GitHub Releases | `references/releases.md` |
| Creating, linking, or closing GitHub issues | `references/issues.md` |
| New repo, .gitignore, PR template, repo settings, branch protection, recording conventions | `references/repo-setup.md` |

`examples/feature-to-merge.md` shows a complete session (dirty main → branch → commits → PR → squash merge → cleanup) in the expected format. Skim it the first time you use this skill.

## Hard limits

These exist because each one can silently destroy work or mislead later readers:

- Never overwrite or discard uncommitted changes. Check `git status` before any operation that touches the working tree (`switch`, `reset`, `rebase`, `stash`, `pull`, `checkout`). If the tree is dirty and the operation needs it clean, propose committing or `git stash push -m "git-flow: <reason>"`, and remind the user (or restore yourself, with approval) afterwards.
- Never use `git push --force` (use `--force-with-lease`), `--no-verify`, `git clean -fdx`, `git filter-branch`, or `git reset --hard` without the destructive-operation protocol.
- Never edit git config, credentials, or remotes unless asked.
- Never commit files the user didn't intend, and never commit secrets. If a secret was already committed, read the secrets section of `references/history-rewrite.md`.
- Never fabricate history. No backdated commits, invented authors, or messages claiming work that isn't in the diff.
- If the user asks for something risky, explain the risk once, clearly. Then it's their call.
