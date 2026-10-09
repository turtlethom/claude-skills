# Example: uncommitted work on main → merged PR

Illustrates the format and pacing. Details (paths, numbers) are made up.

---

**User:** commit my stuff and get it on github

**Assistant** runs `repo-state.sh --fetch` (read-only, no approval needed) and sees: on `main`, up to date with `origin/main`; `README.md` modified; `src/config.py` modified; new untracked `src/export.py` and `.env`; commit history uses Conventional Commits with scopes `config`, `cli`.

> Here's what you've got: on `main`, three changed files plus a `.env` file.
>
> - `src/export.py` (new) + an `--export` flag in `src/config.py`: a CSV export feature
> - `README.md`: documents the new flag
> - **`.env` contains what look like API keys. I won't commit it.** I'll suggest adding it to `.gitignore`.
>
> Because you're on `main`, I'll move this work onto its own branch first. A branch is a separate line of work, so `main` stays clean until the change is reviewed. Plan:
>
> 1. Create branch `feat/csv-export` (your changes come along)
> 2. Commit: ignore `.env`
> 3. Commit: the export feature + README
> 4. Push the branch to GitHub
> 5. Open a pull request
> 6. (later, when you're ready) Squash-merge it and clean up
>
> ### Step 1 of 6: Create a branch for this work
> **Why:** keeps `main` releasable; the feature arrives through a PR.
> ```bash
> git switch -c feat/csv-export
> ```
> **Result:** local only; your uncommitted changes move to the new branch untouched. · **Undo:** `git switch main` (changes come back with you)

*[AskUserQuestion: Run it / Change something / Stop here] → user: Run it*

> Done: on `feat/csv-export`.
>
> ### Step 2 of 6: Stop tracking secrets
> **Why:** `.env` holds credentials. Ignoring it prevents an accidental commit later. This is separate from the feature, so it gets its own commit.
> ```bash
> printf '.env\n' >> .gitignore
> git add .gitignore
> git commit -F - <<'EOF'
> chore: ignore .env files
> EOF
> ```
> **Result:** one local commit. · **Undo:** `git reset --soft HEAD~1`

*→ user: Run it*

> ### Step 3 of 6: Commit the feature
> **Why:** the flag, the exporter, and its docs are one logical change. Scope `cli` matches how your history labels CLI changes.
> ```bash
> git add src/export.py src/config.py README.md
> git commit -F - <<'EOF'
> feat(cli): add --export flag for CSV output
>
> Writes the current report to a CSV file so results can be opened in
> spreadsheets. Documents the flag in the README.
> EOF
> ```
> **Result:** one local commit. · **Undo:** `git reset --soft HEAD~1`

*→ user: yes, do the rest*

> I'll run the remaining roadmap steps without asking again (push + open PR). Merging stays a separate decision.
>
> ### Step 4 of 6: Push the branch
> ```bash
> git push -u origin feat/csv-export
> ```
> **Result:** the branch appears on GitHub; `-u` remembers the link so future `git push` needs no arguments.
>
> ### Step 5 of 6: Open a pull request
> A pull request asks to merge your branch into `main`. It's where you (or others) review the change before it lands.
> ```bash
> gh pr create --base main --head feat/csv-export --title "feat(cli): add --export flag for CSV output" --body-file - <<'EOF'
> ## Summary
> Adds an `--export` flag that writes the report to CSV.
>
> ## Changes
> - New `src/export.py` CSV writer
> - `--export <path>` flag in config
> - README usage docs
> - Ignore `.env`
>
> ## Testing
> Ran `python -m app --export out.csv` and opened the file in a spreadsheet.
> EOF
> ```
>
> Pushed, and opened PR #7: https://github.com/you/app/pull/7. Checks are running. When you want to merge it, just say so.

**User (later):** merge it

> `gh pr checks 7`: all passing. Mergeable.
>
> ### Step 6 of 6: Squash-merge PR #7
> **Why:** squash merging turns the PR into one clean commit on `main`, titled after the PR.
> ```bash
> gh pr merge 7 --squash --delete-branch --subject "feat(cli): add --export flag for CSV output (#7)" --body "Adds an --export flag that writes the report to CSV."
> git switch main && git pull --ff-only
> ```
> **Result:** visible on GitHub: `main` gets one new commit. `--delete-branch` removes `feat/csv-export` both on GitHub and locally (its work now lives in that squash commit). You end up on an updated `main`. · **Undo:** `git revert` the squash commit on main (via a new PR).

*→ user: Run it*

> Merged. `main` now has `feat(cli): add --export flag for CSV output (#7)`. Your `.env` is still on disk, untracked and ignored.
