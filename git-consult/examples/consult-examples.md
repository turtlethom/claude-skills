# Examples: git-consult answers

These show the tone, length, and shape. Repo details are illustrative.

---

## A decision question

**User:** should i rebase or merge main into my branch? there's new stuff on main

*(Snapshot: on `feat/search`, 4 commits ahead, 3 behind `origin/main`; branch pushed; the repo squash-merges PRs; one author.)*

**Situation:** `feat/search` has 4 commits that are already on GitHub, and `main` has 3 new commits you don't have yet.

**Recommendation:** merge `main` into your branch.

**Why:** your branch is already pushed, so rebasing would mean force-pushing. That works, but it's an extra risk you don't need. Your repo squash-merges PRs, so the merge commit never shows up on `main`, and history stays just as clean either way.

**Commands** (for reference; say "do it" and git-flow will run them step by step with your approval):
```bash
git fetch
git merge origin/main
git push
```

**Risks / undo:** if it conflicts, you can stop with `git merge --abort` and nothing changes. After the merge, `git reset --hard ORIG_HEAD` undoes it, but only before you push.

---

## A history audit

**User:** /git-consult can my commit history be better? it's just one commit

*(Snapshot: 1 commit "Initial commit" on main, pushed; 9 files across `review-nvim/`; private repo; no tags, no PRs, no other contributors.)*

**Situation:** everything is in a single pushed commit, `0b7d132 Initial commit`. No tags, PRs, or other contributors depend on it.

**Recommendation:** either leave it and start clean conventions from here (no risk), or split it into 2–3 logical commits now (low risk, since nobody else depends on it yet). I'd split only if a readable "how this repo was built" history matters to you. Otherwise, start the new conventions with your next commit.

**Why:** the honest limit is that one commit doesn't record the order things were actually written in. A split can show *structure* (skill, then references, then examples), not the real timeline. I won't invent dates.

If you want the split, here's the plan:

| # | New commit | From |
|---|---|---|
| 1 | `feat(review-nvim): add neovim config review skill` | `review-nvim/SKILL.md` |
| 2 | `docs(review-nvim): add reference guides and example` | `review-nvim/references/`, `review-nvim/examples/` |

**Verification:** final files identical to today's (`git diff` against a backup is empty).
**Publishing:** this rewrites `main`, so it needs a force push. git-flow makes a backup branch first and asks for a separate confirmation.

Say *do it* to have git-flow carry this out, or *leave it* and I'll suggest conventions for going forward.
