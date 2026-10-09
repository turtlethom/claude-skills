# Resolving conflicts

A conflict happens when two lines of work changed the same part of a file and Git can't tell which version to keep. It pauses the merge/rebase/cherry-pick and leaves markers in the file. Nothing is lost while it's paused, and `--abort` always returns to the starting point.

## 1. Understand the situation

```bash
git status                                   # which operation, which files
git diff --name-only --diff-filter=U         # just the conflicted files
```

**"Ours" and "theirs" depend on the operation. Get this right when explaining:**

| Operation | `ours` / HEAD / upper side | `theirs` / lower side |
|---|---|---|
| `git merge X` (on branch B) | B, the branch you're on | X, the branch being merged in |
| `git rebase main` (on branch B) | **main** (the base being replayed onto) | **your commit from B** being replayed |
| `git cherry-pick C` | your current branch | commit C |
| `git stash pop` | your current working state | the stash |

During a rebase the sides look reversed to most people. Always describe them as "main's version" vs "your branch's version", never just "ours/theirs".

## 2. For each conflicted file

Read the whole file, not just the markers: the surrounding code decides the right answer. When it's unclear what each side intended, look at the three versions and the history:

```bash
git show :1:<file>   # common ancestor (base)
git show :2:<file>   # ours
git show :3:<file>   # theirs
git log --oneline --left-right --merge -- <file>   # merges: the commits on each side that touched it
git log --oneline -3 origin/main -- <file>         # rebases: recent upstream changes to it
```

Present each conflict to the user:

````markdown
**<file>: conflict <n> of <total>**
- main's version: <what it does / why it changed>
- your branch's version: <what it does / why it changed>
- **Proposed resolution:** <keep one / combine both / rewrite>, because <reason>
```diff
<the resolved hunk>
```
````

Resolution principles:
- **Combine intent, not text.** Often both sides are needed, e.g. main renamed a function while your branch added a call to it. Then the right resolution uses the new name in your new call.
- Never resolve by blindly taking one whole side (`git checkout --ours/--theirs`) unless you've confirmed the other side's changes are truly unwanted or already included. Say which one it is.
- **Lockfiles** (`package-lock.json`, `yarn.lock`, `Cargo.lock`, `poetry.lock`, `lazy-lock.json`...): don't hand-merge. Take one side, then regenerate with the package manager and review the result.
- **Generated files:** regenerate rather than merge.
- **Binary files:** you can't merge them. Ask which version to keep.
- **Deleted on one side, modified on the other:** ask the user. Either the deletion or the modification is wrong, and only they know which.

## 3. Apply and continue

After approval, edit the file to the shown resolution. Make sure no `<<<<<<<`, `=======`, `>>>>>>>` markers remain (`git diff --check` flags leftovers). Then:

```bash
git add <file>
# when all files are resolved:
GIT_EDITOR=true git rebase --continue      # or: git merge --continue / git cherry-pick --continue
```

A rebase may stop again at a later commit with new conflicts. Repeat per commit and tell the user which commit (`n of total`) you're on.

If the project has tests or a build, offer to run them after resolution. A conflict-free merge can still be semantically broken.

## 4. Bail out

At any point: `git rebase --abort` / `git merge --abort` / `git cherry-pick --abort`. That returns everything to the moment before the operation started. Offer this whenever the conflicts turn out larger or more confusing than expected. Often a better strategy follows: merge instead of rebase, or rebase in smaller steps.

## 5. Preventing conflicts

- Keep branches short-lived and sync with main regularly.
- Don't mix reformatting with real changes. Formatting changes conflict with everything.
- Coordinate before two branches restructure the same file.
