#!/usr/bin/env bash
# Read-only snapshot of a Git repository, for the git-consult and git-flow skills.
#
# Usage: repo-state.sh [--fetch] [path]
#   --fetch  run `git fetch --prune` first so ahead/behind counts are current.
#            This only updates remote-tracking refs (origin/*); it never touches
#            your branches, commits, stashes, or working tree.
#
# Everything else is read-only: it never stages, commits, checks out, or writes files.

set -u

fetch=0
dir=.
for arg in "$@"; do
  case $arg in
    --fetch) fetch=1 ;;
    -h|--help) sed -n '2,10p' "$0"; exit 0 ;;
    *) dir=$arg ;;
  esac
done

cd "$dir" 2>/dev/null || { echo "error: cannot cd to $dir"; exit 1; }
if ! git rev-parse --git-dir >/dev/null 2>&1; then
  echo "NOT A GIT REPOSITORY: $(pwd)"
  exit 2
fi

export GIT_TERMINAL_PROMPT=0 GIT_PAGER=cat PAGER=cat GH_PAGER=cat GH_PROMPT_DISABLED=1

# Use `timeout` for network calls when it exists (it is missing on stock macOS).
t() { if command -v timeout >/dev/null 2>&1; then timeout "$@"; else shift; "$@"; fi; }
section() { printf '\n## %s\n' "$1"; }
limit() { awk -v n="$1" 'NR<=n {print} END {if (NR>n) printf "... (%d more)\n", NR-n}'; }

root=$(git rev-parse --show-toplevel)
gitdir=$(git rev-parse --git-dir)
has_commits=0
git rev-parse --verify --quiet HEAD >/dev/null && has_commits=1

echo "# Repository state: $root"

if [ "$fetch" = 1 ]; then
  section "Fetch"
  if t 30 git fetch --prune --quiet 2>&1; then
    echo "fetched (remote-tracking refs updated)"
  else
    echo "fetch failed or timed out; remote comparisons below may be stale"
  fi
fi

# ---------------------------------------------------------------- HEAD
section "HEAD"
branch=$(git symbolic-ref --quiet --short HEAD)
if [ -n "$branch" ]; then
  echo "branch: $branch"
else
  echo "DETACHED HEAD at $(git rev-parse --short HEAD 2>/dev/null)"
fi
[ "$has_commits" = 0 ] && echo "no commits yet"

upstream=$(git rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null)
if [ -n "$upstream" ]; then
  counts=$(git rev-list --left-right --count "$upstream...HEAD" 2>/dev/null)
  behind=${counts%%[[:space:]]*}
  ahead=${counts##*[[:space:]]}
  echo "upstream: $upstream (ahead $ahead, behind $behind)"
else
  echo "upstream: none (branch has never been pushed, or is not tracking a remote branch)"
fi

default=$(git symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null)
default=${default#origin/}
if [ -z "$default" ]; then
  for b in main master trunk; do
    if git show-ref --verify --quiet "refs/heads/$b" || git show-ref --verify --quiet "refs/remotes/origin/$b"; then
      default=$b; break
    fi
  done
fi
echo "default branch: ${default:-unknown}"

# ---------------------------------------------------------------- in-progress operations
section "In-progress operation"
busy=0
[ -d "$gitdir/rebase-merge" ] || [ -d "$gitdir/rebase-apply" ] && { echo "REBASE in progress (git rebase --continue | --abort)"; busy=1; }
[ -f "$gitdir/MERGE_HEAD" ] && { echo "MERGE in progress (git merge --continue | --abort)"; busy=1; }
[ -f "$gitdir/CHERRY_PICK_HEAD" ] && { echo "CHERRY-PICK in progress (git cherry-pick --continue | --abort)"; busy=1; }
[ -f "$gitdir/REVERT_HEAD" ] && { echo "REVERT in progress (git revert --continue | --abort)"; busy=1; }
[ -f "$gitdir/BISECT_LOG" ] && { echo "BISECT in progress (git bisect reset)"; busy=1; }
[ "$busy" = 0 ] && echo "none"

conflicts=$(git diff --name-only --diff-filter=U 2>/dev/null)
[ -n "$conflicts" ] && { echo "UNRESOLVED CONFLICTS:"; echo "$conflicts" | sed 's/^/  /'; }

# ---------------------------------------------------------------- working tree
section "Working tree"
status=$(git status --porcelain=v1 -uall 2>/dev/null)
if [ -z "$status" ]; then
  echo "clean"
else
  staged=$(echo "$status" | grep -c '^[MADRC]')
  unstaged=$(echo "$status" | grep -c '^.[MD]')
  untracked=$(echo "$status" | grep -c '^??')
  echo "staged: $staged  unstaged: $unstaged  untracked: $untracked"
  echo "$status" | limit 40
  if [ "$has_commits" = 1 ]; then
    s=$(git diff --cached --stat | tail -1); [ -n "$s" ] && echo "staged diff:  $s"
    s=$(git diff --stat | tail -1);          [ -n "$s" ] && echo "unstaged diff: $s"
  fi
fi

# Files that probably should not be committed: secrets and large files.
flag=$(echo "$status" | sed -n 's/^?? //p; s/^A  //p' |
  grep -Ei '(^|/)(\.env(\..*)?|.*\.pem|.*\.key|id_(rsa|ed25519|ecdsa)|.*credentials.*|.*secret.*|\.npmrc|\.pypirc)$' || true)
big=$(echo "$status" | sed -n 's/^?? //p; s/^A  //p' | while IFS= read -r f; do
  [ -f "$f" ] && [ "$(wc -c <"$f")" -gt 5000000 ] && echo "$f ($(( $(wc -c <"$f") / 1000000 ))MB)"
done)
if [ -n "$flag" ] || [ -n "$big" ]; then
  echo "REVIEW BEFORE COMMITTING:"
  [ -n "$flag" ] && echo "$flag" | sed 's/^/  possible secret: /'
  [ -n "$big" ] && echo "$big" | sed 's/^/  large file: /'
fi

# ---------------------------------------------------------------- stash
section "Stashes"
stashes=$(git stash list 2>/dev/null)
if [ -n "$stashes" ]; then echo "$stashes" | limit 10; else echo "none"; fi

# ---------------------------------------------------------------- history
if [ "$has_commits" = 1 ]; then
  section "Recent history ($(git rev-list --count HEAD) commits on HEAD)"
  git log --oneline --graph --decorate -n 15

  section "Commit message style (last 30 subjects)"
  subjects=$(git log -n 30 --no-merges --format=%s)
  total=$(echo "$subjects" | grep -c .)
  conv=$(echo "$subjects" | grep -cE '^[a-z]+(\([^)]+\))?!?: .')
  echo "conventional-commit style: $conv of $total"
  scopes=$(echo "$subjects" | sed -nE 's/^[a-z]+\(([^)]+)\)!?: .*/\1/p' | sort | uniq -c | sort -rn | head -8 | awk '{print $2"("$1")"}' | tr '\n' ' ')
  [ -n "$scopes" ] && echo "scopes used: $scopes"
fi

# ---------------------------------------------------------------- branches
section "Local branches (most recent first)"
git branch -vv --sort=-committerdate 2>/dev/null | limit 15
gone=$(git branch -vv 2>/dev/null | grep ': gone]' | sed 's/^[* ] *//; s/ .*//')
[ -n "$gone" ] && echo "upstream deleted (likely merged): $(echo $gone)"
if [ -n "$default" ] && git show-ref --verify --quiet "refs/heads/$default"; then
  merged=$(git branch --merged "$default" --format='%(refname:short)' 2>/dev/null | grep -vx "$default")
  [ -n "$merged" ] && echo "fully merged into $default: $(echo $merged)"
fi

# ---------------------------------------------------------------- tags & remotes
section "Tags"
if [ -n "$(git tag)" ]; then
  echo "latest: $(git describe --tags --abbrev=0 2>/dev/null || echo 'none reachable from HEAD')"
  git tag --sort=-creatordate | limit 5
else
  echo "none"
fi

section "Remotes"
remotes=$(git remote -v)
if [ -n "$remotes" ]; then echo "$remotes"; else echo "none"; fi

# ---------------------------------------------------------------- conventions
section "Project conventions found"
found=0
for f in CLAUDE.md .claude/CLAUDE.md CONTRIBUTING.md .github/CONTRIBUTING.md docs/CONTRIBUTING.md \
         .github/pull_request_template.md .github/PULL_REQUEST_TEMPLATE.md .github/PULL_REQUEST_TEMPLATE \
         .github/ISSUE_TEMPLATE .github/workflows .github/CODEOWNERS CODEOWNERS \
         commitlint.config.js commitlint.config.cjs commitlint.config.mjs commitlint.config.ts \
         .commitlintrc .commitlintrc.json .commitlintrc.yml .commitlintrc.yaml .czrc .cz.toml .gitmessage \
         .pre-commit-config.yaml .husky .lefthook.yml lefthook.yml .releaserc .releaserc.json release-please-config.json \
         CHANGELOG.md .gitignore .gitattributes; do
  if [ -e "$root/$f" ]; then echo "  $f"; found=1; fi
done
[ "$found" = 0 ] && echo "  none"
[ -e "$root/.gitignore" ] || echo "  (no .gitignore)"
if [ -e "$root/CLAUDE.md" ] && grep -qiE '^#+ .*(git|commit|branch)' "$root/CLAUDE.md"; then
  echo "  CLAUDE.md has a Git-related section: read it"
fi
hooks=$(ls "$gitdir/hooks" 2>/dev/null | grep -v '\.sample$')
[ -n "$hooks" ] && echo "  active git hooks: $(echo $hooks)"
hp=$(git config core.hooksPath); [ -n "$hp" ] && echo "  core.hooksPath: $hp"

section "Git config"
echo "user: $(git config user.name || echo UNSET) <$(git config user.email || echo UNSET)>"
for k in pull.rebase pull.ff commit.gpgsign init.defaultBranch; do
  v=$(git config "$k"); [ -n "$v" ] && echo "$k: $v"
done

# ---------------------------------------------------------------- GitHub
if git remote -v | grep -q 'github\.com' && command -v gh >/dev/null 2>&1; then
  section "GitHub"
  if t 15 gh auth status >/dev/null 2>&1; then
    t 15 gh repo view --json nameWithOwner,isPrivate,defaultBranchRef,viewerPermission,squashMergeAllowed,mergeCommitAllowed,rebaseMergeAllowed,deleteBranchOnMerge \
      --template '{{.nameWithOwner}} ({{if .isPrivate}}private{{else}}public{{end}}, you: {{.viewerPermission}}), default branch: {{.defaultBranchRef.name}}
merge methods allowed: squash={{.squashMergeAllowed}} merge={{.mergeCommitAllowed}} rebase={{.rebaseMergeAllowed}}; delete branch on merge={{.deleteBranchOnMerge}}
' 2>&1 || echo "gh repo view failed"
    if [ -n "$branch" ]; then
      pr=$(t 15 gh pr view --json number,title,state,isDraft,url --template '#{{.number}} {{.title}} [{{.state}}{{if .isDraft}}, draft{{end}}] {{.url}}' 2>/dev/null)
      echo "PR for $branch: ${pr:-none}"
    fi
    open=$(t 15 gh pr list --state open --limit 10 2>/dev/null)
    if [ -n "$open" ]; then echo "open PRs:"; echo "$open" | sed 's/^/  /'; else echo "open PRs: none"; fi
    issues=$(t 15 gh issue list --state open --limit 5 2>/dev/null)
    [ -n "$issues" ] && { echo "open issues (latest 5):"; echo "$issues" | sed 's/^/  /'; }
  else
    echo "gh is installed but not logged in (gh auth login)"
  fi
fi

exit 0
