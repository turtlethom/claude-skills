# Auditing history and planning a rewrite

Goal: tell the user honestly how readable and useful their history is, and, when it's worth it, produce a precise plan that git-flow can execute safely. Many histories are fine as they are. "Leave it" is a valid conclusion.

## 1. Gather evidence (read-only)

```bash
git log --graph --oneline --decorate --all -50
git log --reverse --format='%h %ad %an%n  %s' --date=short     # chronological view
git log --stat --format='--- %h %s' -20                         # what each commit touched
git shortlog -sn                                                # authors
git log --format='%s' | awk '{print length}' | sort -n | tail -3   # longest subjects
git rev-list --count HEAD; git branch -r --contains <oldest-sha-you-would-change>
```

For a candidate commit, `git show --stat <sha>` shows whether it mixes concerns. Read real diffs before judging. A commit named "update" may be perfectly scoped.

## 2. What to look for

| Finding | Why it matters | Typical fix |
|---|---|---|
| Vague messages (`update`, `fix`, `wip`, `asdf`) | `log`/`blame` can't explain why code changed | reword |
| Mixed concerns in one commit (feature + refactor + unrelated fix) | Hard to review, revert, or bisect | split |
| Long "fix typo" / "oops" chains after a commit | Noise that hides the real change | fixup into the original |
| One giant initial/"everything" commit | No story at all | split into logical sequence (see §4) |
| Inconsistent style (some conventional, some not) | Tooling (changelogs, versioning) can't rely on it | reword to the project's convention |
| Merge commits from `git pull` on main ("Merge branch 'main' of ...") | Noisy, non-linear main | usually leave; going forward use `pull --ff-only`/PRs |
| Committed secrets, large binaries, build output | Security / repo size | **secrets: rotate first**; then remove (git-flow `history-rewrite.md` §7) |
| Commits that break the build mid-history | `git bisect` becomes unreliable | squash with the commit that fixed it, if unpushed/acceptable |

## 3. Decide whether a rewrite is worth it

Weigh **benefit** (how much more understandable it becomes) against **cost**: which commits are pushed, whether anyone else has them, open PRs based on them, tags pointing into the range, and the user's comfort with force-pushing.

| Scope | Default recommendation |
|---|---|
| Unpushed commits on a feature branch | Rewrite freely if it helps; low risk |
| Pushed feature branch, only the user uses it | Fine with backup + `--force-with-lease`; or simply rely on the squash merge, which cleans it up anyway |
| main, solo repo, early stage, no tags/forks/collaborators | Reasonable with backup + double confirmation; the best time is now, before others depend on it |
| main with collaborators, forks, tags, or releases | Generally **don't**. Improve conventions going forward instead, and say why |

If you recommend against rewriting, say what to do instead (conventions in `CLAUDE.md`, squash merges, commit-msg linting) so the history improves from here on.

## 4. The plan format (hand-off to git-flow)

```markdown
## History rewrite plan: <branch>, <range>

**Scope:** <N> commits, <oldest>..<newest>, pushed: yes/no, others affected: <who / nobody known>
**Risk:** low / medium / high, because <reason>
**Backup:** `backup/<branch>-<timestamp>` created before starting

| # | New commit (message) | Built from | Technique |
|---|---|---|---|
| 1 | `chore: add .gitignore` | part of 0b7d132 (.gitignore) | split |
| 2 | `feat(review-nvim): add review skill` | rest of 0b7d132 | split |
| 3 | `docs(review-nvim): add classification guide` | a1b2c3d + d4e5f6a ("wip", "typo") | squash + reword |

**Verification:** `git diff backup/<...> HEAD` is empty (final files identical; only history changes)
**Publishing:** `git push --force-with-lease=<branch>:<old-remote-sha>`. <Second confirmation required for main.> Other clones must `git fetch && git reset --hard origin/<branch>`.
**Dates:** original author dates are preserved where commits are kept; new commits created by splitting get the current date. No dates are fabricated.
```

Then offer: "Say *do it* and git-flow will execute this step by step with your approval." On "do it", invoke git-flow with the plan.

## 5. Honesty constraints

- A rewrite makes history **readable**, not more **truthful** than the evidence. Don't propose invented timelines, backdated commits, or messages describing work that isn't in the diff.
- If the user asks for "the history of what really happened" and the repo has one commit, say plainly that the real sequence wasn't recorded. A logical split is the honest best: it explains *structure*, not chronology.
- The final tree must equal the original unless the user explicitly wants content changes. Those are separate commits on top, not hidden inside the rewrite.
