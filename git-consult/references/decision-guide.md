# Decision guide: which Git operation, and why

Two facts decide most Git choices. Establish them from the repo before recommending:

1. **Are the commits involved pushed?** `git branch -r --contains <sha>` (empty means local only), or `git log @{u}..HEAD` (lists unpushed commits).
2. **Does anyone else build on this branch?** Main almost always counts as shared. A personal feature branch usually doesn't, though the user may have pulled it on another machine.

**Rule of thumb:** rewrite freely what's local; never rewrite what others have without agreement; on shared history, *add* commits (merge, revert) instead of *replacing* them (rebase, reset, amend).

## Contents
1. Integrating changes: merge vs rebase vs squash
2. Moving specific commits: cherry-pick
3. Undoing things: revert vs reset vs restore vs amend
4. Setting work aside: stash vs WIP commit vs branch
5. Recovery: reflog
6. Pull strategies
7. PR merge methods

## 1. Integrating changes: merge vs rebase

| Situation | Recommend | Why |
|---|---|---|
| Bring main's new commits into your **unpushed** feature branch | `git rebase origin/main` | Linear history, no extra merge commit; nobody else has these commits. |
| Same, but the branch is **already pushed** | `git merge origin/main` | No force push needed. With squash-merge PRs the merge commit never reaches main anyway. |
| Same, branch pushed, user is the only user and wants it linear | rebase + `push --force-with-lease` | Acceptable with approval. Mention that other clones need resetting. |
| Finish a feature into main | Via PR, using the repo's merge method (default squash) | Review trail; main stays clean. |
| Many conflicts expected during rebase | merge instead | A merge resolves conflicts once; a rebase may hit them once per commit. |
| **Never** | rebase main (or any shared branch) onto something else | Rewrites everyone's history. |

What each does to history:
- **merge:** keeps both histories, adds a merge commit with two parents. Truthful, but noisy.
- **rebase:** replays your commits on top of the target, creating new SHAs. Linear and clean, but it rewrites history.
- **squash (merge --squash / PR squash):** collapses the branch into one new commit on the target. Very clean main; branch-level detail lives only in the PR.

## 2. cherry-pick

Copies one or more specific commits onto the current branch as new commits.

Use it for:
- Backporting a fix to a release/maintenance branch.
- Rescuing a commit made on the wrong branch (then remove it from the wrong branch: `reset` if unpushed, `revert` if pushed).
- Taking one useful commit out of an abandoned branch.

Avoid it as a substitute for merging whole branches: duplicated commits (same change, different SHAs) cause confusing conflicts later. Use `cherry-pick -x` on long-lived branches so the message records the original SHA.

## 3. Undoing things

| Goal | Command | Rewrites history? | Safe on pushed commits? |
|---|---|---|---|
| Unstage, keep edits | `git restore --staged <file>` | no | yes |
| Throw away edits to a file | `git restore <file>` | no, but **destroys uncommitted edits** | yes |
| Fix message/content of the last commit | `git commit --amend` | yes (last commit) | no (needs force push) |
| Undo last N commits, keep changes staged | `git reset --soft HEAD~N` | yes | no |
| Undo last N commits, keep changes unstaged | `git reset HEAD~N` (`--mixed`) | yes | no |
| Undo commits **and discard** their changes | `git reset --hard <sha>` | yes, and **destroys work** | no |
| Undo a pushed commit | `git revert <sha>` | no: adds an inverse commit | **yes, the right tool** |
| Undo a pushed merge | `git revert -m 1 <merge-sha>` | no | yes, but re-merging that branch later needs care (revert the revert) |
| Undo a squash-merged PR | `git revert <squash-sha>`, via a new PR | no | yes |

Decision path: pushed → **revert**. Unpushed → **reset/amend** (soft/mixed to keep work; hard only to deliberately discard, with a backup branch first).

## 4. Setting work aside

| Situation | Recommend |
|---|---|
| Quick interruption, back in minutes, same branch | `git stash push -m "<what this is>"`, then `git stash pop` |
| Interruption of unknown length, or the work matters | commit it on a branch (`wip: ...` on an unpushed feature branch is fine; tidy before the PR) |
| Started work on main by mistake | `git switch -c <new-branch>`. Uncommitted changes move along; no stash needed. |
| Untracked files too | `git stash push -u -m "..."` |

Stashes are easy to forget and aren't backed up to the remote. If the snapshot shows old stashes, mention them.

## 5. Recovery: reflog

`git reflog` records every position HEAD has been at for ~90 days, including commits "lost" to reset, rebase, amend, or a deleted branch. To recover: find the entry, then `git branch rescue/<name> <sha>` (non-destructive) and inspect. Uncommitted changes that were never staged or stashed are **not** recoverable by Git. That's why the skills never discard uncommitted work.

Dropped stash: `git fsck --no-reflog | grep 'dangling commit'` and inspect the candidates with `git show`.

## 6. Pull strategies

- On main (or any branch you don't commit to directly): `git pull --ff-only`. It fails loudly instead of creating a surprise merge if something's off.
- On your feature branch: `git pull --rebase` if unpushed or only yours; otherwise a normal merge pull.
- `fatal: Need to specify how to reconcile divergent branches` means the local branch and remote both have new commits. Diagnose *why* before choosing (often a commit made on main that belongs on a branch).

## 7. PR merge methods

| Method | Main's history | Choose when |
|---|---|---|
| **Squash** (default) | one commit per PR | Most projects, especially solo/small-team; branch commits can be messy |
| Merge commit | all branch commits + a merge commit | Long-lived branches; individual commits are meaningful and well-crafted |
| Rebase | all branch commits, linear, no merge commit | Every commit on the branch is clean and independently meaningful |

Consistency matters more than the choice. Recommend configuring the repo to allow only the chosen method (git-flow's `references/repo-setup.md`).
