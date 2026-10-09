# Repository setup and hygiene

Use when a repo is new, missing basics (no `.gitignore`, README, or remote), or the user wants to make it "properly organized". Propose only what's missing, as a short checklist the user can pick from. Don't impose all of it. Each file is created on a branch and committed with the normal flow. A brand-new repo with no commits yet is the exception: an initial commit directly on main is fine.

## Checklist

| Item | Commit | Notes |
|---|---|---|
| `.gitignore` | `chore: add .gitignore` | Use GitHub's maintained templates: `gh api /gitignore/templates` lists them; `gh api /gitignore/templates/Python --jq .source` fetches one. Combine language + OS/editor entries (`.DS_Store`, `.idea/`, `*.swp`). Check `git ls-files -i -c --exclude-standard` afterwards: files already tracked aren't affected by `.gitignore`, and removing them needs `git rm --cached` (a separate, explicit step). |
| `README.md` | `docs: add README` | What it is, how to install/use it, project layout. Draft from the actual code; don't invent features. |
| `LICENSE` | `chore: add MIT license` (etc.) | **Ask.** License choice is a legal decision. Offer common options (MIT, Apache-2.0, GPL-3.0, none/"all rights reserved") with a one-line description each. Never pick silently. |
| PR template | `chore: add pull request template` | `.github/pull_request_template.md`, using the body template from `conventions.md`. |
| Issue templates | `chore: add issue templates` | Optional: `.github/ISSUE_TEMPLATE/bug_report.md` and `feature_request.md`. |
| Git conventions in `CLAUDE.md` | `docs: document git conventions` | See below. |
| `.gitattributes` | `chore: add .gitattributes` | Only if needed: line-ending normalization (`* text=auto`), or marking generated/lock files (`linguist-generated`). |

## Recording conventions for future sessions

Write the agreed workflow into a `## Git conventions` section of the repo's `CLAUDE.md`, creating the file if needed. Claude Code reads that file in every session, and both git skills treat it as the repo's rules. Keep it short and factual:

```markdown
## Git conventions
- Workflow: GitHub Flow. Branch from main as `<type>/<desc>`, open a PR, squash merge.
- Commits: Conventional Commits. Scopes are the top-level folder names (e.g. `review-nvim`, `git-flow`).
- Never push directly to main; never force-push main.
- Releases: none yet / tag `vX.Y.Z` on main after merge.
```

## GitHub repository settings (write steps; they change GitHub, not files)

Match the settings to the agreed merge strategy so the GitHub UI can't drift from it:

```bash
gh repo edit --enable-squash-merge --enable-merge-commit=false --enable-rebase-merge=false --delete-branch-on-merge
```

Check current values first. The snapshot's GitHub section shows allowed merge methods and delete-branch-on-merge.

## Branch protection for main

Protection makes GitHub enforce what the skills already do: no direct pushes or force pushes to main, changes only through PRs.

- **Availability:** branch protection and rulesets are free for **public** repos. For **private** repos they need a paid plan (GitHub Pro/Team). On a free plan the API returns 403 with "Upgrade to GitHub Pro". In that case explain this and rely on the skill's own discipline.
- **Solo developers:** don't require approving reviews. You can't approve your own PR, so you'd be locked out. Require a PR with 0 approvals instead.

```bash
gh api -X PUT repos/{owner}/{repo}/branches/main/protection --input - <<'EOF'
{
  "required_status_checks": null,
  "enforce_admins": false,
  "required_pull_request_reviews": { "required_approving_review_count": 0 },
  "restrictions": null,
  "allow_force_pushes": false,
  "allow_deletions": false
}
EOF
```

`enforce_admins: false` leaves the owner an emergency bypass. Mention this trade-off and let them choose `true` for strictness. If the repo has CI, offer to add the CI job names under `required_status_checks` (`{"strict": true, "contexts": ["<check name>"]}`); `gh pr checks` on a recent PR shows the names.

## Ongoing hygiene (offer when the snapshot shows it's needed)

- Stale branches: upstream `gone` or merged. See *Clean up* in SKILL.md.
- Old stashes: list them with their messages and ask which to keep. `git stash drop` is destructive.
- Large files: anything over a few MB in history slows every clone. Suggest Git LFS for genuinely binary assets **before** they're committed. Removing them from existing history is a rewrite (`history-rewrite.md`).
- Tracked files that should be ignored: `git rm --cached <file>` + `.gitignore` entry, in one `chore:` commit.
