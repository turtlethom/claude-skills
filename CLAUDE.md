# claude-skills

Personal Claude Code skills, one folder per skill (`<name>/SKILL.md` plus
optional `references/`, `examples/`, `scripts/`). Each folder is symlinked
into `~/.claude/skills/`, so whatever is checked out here — including
uncommitted edits on a feature branch — is the live version.

## Git conventions
- **Workflow:** GitHub Flow. Never commit directly to `main`; branch as
  `<type>/<short-desc>` (e.g. `feat/git-flow-releases`), open a PR, merge.
- **Commits:** Conventional Commits. Scope = skill folder name
  (`review-nvim`, `git-consult`, `git-flow`); no scope for repo-wide changes
  (`chore: add .gitignore`). One skill per commit when a change spans several.
  - `feat`: new skill or new capability · `fix`: wrong instruction or script bug
  - `docs`: wording/clarity only · `refactor`: restructure without changing behavior
- **Merging:** squash merge by default. Rebase merge when every commit on the
  branch is clean and meaningful on its own (e.g. one commit per skill).
- **History:** never force-push `main`. Tidy unpushed branch commits freely.
- **Shared script:** `git-flow/scripts/repo-state.sh` is a symlink to
  `git-consult/scripts/repo-state.sh`. Edit the git-consult copy.
- **Releases:** none yet.
