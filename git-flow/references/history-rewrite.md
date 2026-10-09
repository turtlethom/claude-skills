# Rewriting history safely

Rewriting history means changing existing commits: rewording, squashing, splitting, reordering, dropping. Every rewrite replaces commits with new ones (new SHAs). That's harmless for commits only you have, and disruptive for commits others have pulled. Policy:

- **Unpushed commits:** tidy freely (still with normal approval for each step).
- **Pushed commits:** backup ref first, explain the force-push consequences, get explicit destructive-operation approval.
- **The default branch (main):** all of the above plus a second, separate confirmation. Also check whether it is protected (`gh api repos/{owner}/{repo}/branches/main/protection`; a 404 means no protection) and whether open PRs are based on the commits being rewritten.

Interactive editors are not available, so `git rebase -i` always runs with a prepared todo list via `GIT_SEQUENCE_EDITOR`, as shown below.

## Contents
1. Preconditions
2. Recipes (amend, soft reset, fixup/autosquash, arbitrary restructure, split, root commit)
3. Verify
4. Push the rewritten history
5. Recover / abort
6. Rebuilding an entire history ("make the history tell the real story")
7. Secrets committed to history

## 1. Preconditions

Check all of these and show them in the plan:

- Working tree clean (`git status --porcelain` empty). Otherwise commit or stash first, with approval.
- No operation in progress (the snapshot's "In-progress operation" says none).
- Which commits are pushed: `git branch -r --contains <sha>` (empty means unpushed). For the whole range: `git log --oneline @{u}..HEAD` lists the unpushed ones.
- Whether anyone else uses the branch. Ask if unsure. For a solo repo, the answer is usually "only me, possibly on other machines". Those clones will need `git fetch && git reset --hard origin/<branch>` afterwards, which you should mention.

**Backup** (always, before any rewrite of more than the last unpushed commit):

```bash
git branch backup/<branch>-$(date +%Y%m%d-%H%M)
```

The backup is local and costs nothing. Keep it until the user has confirmed everything looks right, then offer to delete it.

## 2. Recipes

Use the simplest recipe that does the job. Put scratch files (todo lists, messages) inside the git dir so they are never committed:

```bash
GF="$(git rev-parse --absolute-git-dir)/git-flow"; mkdir -p "$GF"
```

**Reword the last unpushed commit:**
```bash
git commit --amend -F - <<'EOF'
new message
EOF
```

**Squash the last N commits into one:**
```bash
git reset --soft HEAD~N
git commit -F - <<'EOF'
message for the combined commit
EOF
```

**Fold a correction into an older commit** (fixup + autosquash):
```bash
git add <files>
git commit --fixup=<target-sha>
GIT_SEQUENCE_EDITOR=: GIT_EDITOR=true git rebase -i --autosquash <target-sha>~1
```
(If the target is the root commit, use `--root` instead of `<target-sha>~1`.)

**Arbitrary restructure** (reorder, drop, squash groups, reword several): write the todo list yourself. Use `pick` to keep a commit, `fixup` to merge it into the previous one (discarding its message), `drop` to remove it, and `exec git commit --amend --quiet -F <file>` to set the message of the commit just built.

```bash
cat > "$GF/msg1" <<'EOF'
feat(review-nvim): add classification and plugin references
EOF
cat > "$GF/msg2" <<'EOF'
docs: add review example
EOF
cat > "$GF/todo" <<EOF
pick a1b2c3d
fixup d4e5f6a
exec git commit --amend --quiet -F "$GF/msg1"
pick 0a9b8c7
exec git commit --amend --quiet -F "$GF/msg2"
EOF
GIT_SEQUENCE_EDITOR="cp '$GF/todo'" GIT_EDITOR=true git rebase -i <base-sha>
```

`<base-sha>` is the parent of the oldest commit being changed; use `--root` to include the very first commit. List the commits oldest-first, matching `git log --reverse --oneline <base>..HEAD`. Show the user the full todo list and every message in the approval step.

**Split one commit into several:** in the todo list, mark it `edit <sha>`. The rebase stops after applying it. Then:
```bash
git reset HEAD~1                 # undo the commit, keep its changes unstaged
git add <first group>  && git commit -F "$GF/msgA"
git add <second group> && git commit -F "$GF/msgB"
GIT_EDITOR=true git rebase --continue
```
Each `add`/`commit` here is part of the already-approved plan. Only re-ask if you deviate from it.

## 3. Verify

Before declaring success (and before any push), verify:

```bash
git diff --stat backup/<branch>-<stamp> HEAD    # must be EMPTY unless the plan intentionally changed content
git log --oneline backup/<branch>-<stamp>..HEAD # the new commits
git range-diff backup/<branch>-<stamp>...HEAD   # optional: commit-by-commit comparison
```

An empty tree diff proves the final files are byte-identical: only the history changed. Report this to the user. If the diff isn't empty and the plan didn't call for content changes, stop, show the diff, and offer to restore from the backup.

## 4. Push the rewritten history

Only for branches that were already pushed:

```bash
git push --force-with-lease=<branch>:<sha-the-remote-had> origin <branch>
```

Take `<sha-the-remote-had>` from `git rev-parse origin/<branch>` **before** the rewrite and quote it in the plan. This refuses the push if someone (or another machine) pushed in the meantime. For `main`: second confirmation, and if branch protection blocks force pushes, explain the options (temporarily allow force pushes in settings, or don't rewrite) and let the user decide. Never change protection settings without approval.

Afterwards, tell the user what other clones must do (`git fetch && git reset --hard origin/<branch>`, which is destructive for them). Also mention that any open PR from that branch now shows the new commits.

## 5. Recover / abort

- Mid-rebase and something looks wrong: `git rebase --abort` returns to exactly where you started.
- After a finished rewrite: `git reset --hard backup/<branch>-<stamp>` (destructive for the new commits; approval). If there's no backup branch, `git reflog` shows every previous HEAD position.
- Force-pushed and want it back: reset to the backup locally, then force-with-lease push again (approval).

## 6. Rebuilding an entire history

When a repo's history is one giant "Initial commit" or a string of "wip"/"update" commits, a rewrite can make it **readable**: logical, well-labelled commits that a reader can follow. Be honest about the limits. A rewrite can't recover information that was never recorded. In particular:

- **Don't backdate commits or invent a timeline.** Fake author dates make history look more accurate while making it less true. Keep the original dates (rebase preserves author dates by default; new commits get "now"). Only set dates if the user explicitly asks *and* there's real evidence (e.g. file modification times), and say what the evidence was.
- Messages must describe what's actually in each commit's diff.
- The final tree must equal the original (section 3) unless the user wants content changes. Content changes should be separate, ordinary commits on top.

Approach for splitting a single big commit into a logical sequence: on a new branch from the same parent (or an orphan branch for a root commit), add files in dependency order: scaffolding/config first, then core pieces, then features, then docs. Commit each group, then verify the tree equals the original. Building it on a separate branch (e.g. `rewrite/history`) lets the user inspect it before anything replaces `main`. Swapping it in is then a reset + force push of main: the full destructive protocol with second confirmation.

## 7. Secrets committed to history

If a credential was committed:

1. **If it was ever pushed, treat it as leaked. Rotate/revoke it first.** Rewriting history doesn't remove copies from forks, clones, caches, or GitHub's PR refs. Rotation is what actually protects the user.
2. If unpushed: remove it with the recipes above (amend/fixup), add the file to `.gitignore`, and verify with `git log -p -S'<distinctive part of secret>'` that it's gone from the branch.
3. If pushed and the user still wants it purged from history: the recommended tool is `git filter-repo` (separate install), run on a fresh clone, then force-push all affected branches and tags. That's a major destructive operation: walk through it step by step and point to GitHub's "Removing sensitive data from a repository" guide.
