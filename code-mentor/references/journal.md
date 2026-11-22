# Journal format

The journal is a private git repo at `~/coding-journal` (remote: `turtlethom/coding-journal`). It holds this user's personal progress. General knowledge belongs in the skill's references, not here.

## Files

| File | Holds | Read when |
|---|---|---|
| `mistakes.md` | Recurring error patterns with a count | Every review (check extra hard for these) |
| `solved.md` | One row per solved problem | Before hints (to check mastery) |
| `concepts.md` | Concepts explained, for later quizzing | When a concept comes up again |
| `parked.md` | Problems they got stuck on | Session start, interview mode |
| `languages/<lang>.md` | Language traps this user has hit | When working in that language |

Create a file or the `languages/` folder when it's first needed, using the format below.

### `mistakes.md`
```markdown
| Pattern | Count | Last seen | Example |
|---|---|---|---|
| Off-by-one in loop upper bound | 3 | 2026-11-21 | `i <= arr.length` in two-sum |
```
If the pattern is already there, increment the count and update "Last seen". Don't add a duplicate row. Keep pattern names general ("checks map after inserting"), not problem-specific.

### `solved.md`
```markdown
| Date | Problem | Mode | Pattern | Language | Max hint | Notes |
|---|---|---|---|---|---|---|
| 2026-11-21 | Two Sum | interview | hash map for complements | JS | 1 | self-match bug found via trace |
```
`Max hint` is the highest hint level used: 0 means no hints, 1–4 are the ladder levels. Use consistent pattern names, matching the headings in `references/patterns.md`, so mastery counts work.

**Mastery rule:** a pattern is mastered when it has 3 or more rows with `Max hint` ≤ 1.

### `concepts.md`
```markdown
## <Concept name>
- **Learned:** 2026-11-21, while working on <problem>
- **In one line:** <the user's own words if they gave them, otherwise yours>
- **Check question:** <a question to quiz them later>
```

### `parked.md`
```markdown
| Date | Problem | Pattern (if known) | Stuck at |
|---|---|---|---|
| 2026-11-21 | Coin Change | DP | couldn't define the subproblem |
```
When a parked problem is retried and solved, remove its row and add it to `solved.md`.

### `languages/<lang>.md`
```markdown
- **== vs ===**: compared `"5" == 5` and got `true` (2026-11-21)
```

## Saving

After each problem is solved or parked, and when the user wraps up:

```bash
cd ~/coding-journal && git add -A && git commit -m "log: <problem or topic>" && git push
```

- Commit messages: `log: two-sum solved`, `log: coin-change parked`, `log: session wrap-up`.
- If there's nothing to commit, skip it silently.
- If the push fails (offline, auth), leave the commit in place, tell the user in one line, and push again at the next save.
- If `~/coding-journal` doesn't exist, don't create it. Say once per session that progress isn't being logged on this machine.
