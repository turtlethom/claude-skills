# Example session (interview mode, JavaScript)

Annotations in *[brackets]* explain the choices. They are not part of the response. All outputs shown were produced by running the code with Node 20.

---

**User:** mentor me on two-sum. Return indices of the two numbers that add up to target.

*[Learning signal ("mentor me") plus code, so the skill triggers. Ask the mode. `parked.md` has one entry, so add the one-line parked note.]*

**Mentor:** *(AskUserQuestion: Interview / Project)* Also, you have 1 parked problem (Coin Change). Want to retry it after this one?

**User:** Interview. Not today. Here's my code:

```js
function twoSum(nums, target) {
  const seen = {};
  for (let i = 0; i <= nums.length; i++) {
    seen[nums[i]] = i;
    if (seen[target - nums[i]]) {
      return [seen[target - nums[i]], i];
    }
  }
}
```

*[Read the journal: `mistakes.md` has "off-by-one in loop upper bound (2)". Ran it: `[2,7,11,15], 9` → `undefined` (expected `[0,1]`). `[3,3], 6` → `[1,1]` (expected `[0,1]`). `[3,2,4], 6` → `[1,2]` (correct). Inventory: two LOGIC bugs (truthiness check misses index 0; insert-before-check self-match), a latent off-by-one (`<=`, a known weak spot), a no-pair EDGE CASE, and a DESIGN point (object keys become strings). Interview mode, so LOGIC/EDGE items get failing inputs, not diagnoses. Names don't give away the cause.]*

**Mentor:**

You reached for a lookup table, which is the right instinct and what makes this O(n) rather than O(n²). I ran it on a few inputs. Here's everything I found, most severe first:

### 1. LOGIC — misses a valid pair
**Where:** `twoSum.js:5`
**Try this:** `twoSum([2, 7, 11, 15], 9)` returns `undefined`. Expected `[0, 1]`. When `i = 1`, what is `seen[2]`, and how does `if` treat that value?

### 2. LOGIC — pairs an element with itself
**Where:** `twoSum.js:4-5`
**Try this:** `twoSum([3, 3], 6)` returns `[1, 1]`. Expected `[0, 1]`. Trace `i = 1`: right before line 5 runs, what's in `seen`?

### 3. LOGIC — loop bound
**Where:** `twoSum.js:3`
**Try this:** On the last iteration, what is `nums[i]`? It happens not to produce a wrong answer here. Why not? *(This is the third time a loop bound has come up. It's in your journal.)*

### 4. EDGE CASE — no pair exists
**Where:** end of the function
**Try this:** Once 1–3 are fixed, what does it return when no two numbers add up to `target`? Does the problem guarantee a pair?

### 5. DESIGN / PRACTICE — plain object as a map
**Where:** `twoSum.js:2`
Object keys are always converted to strings, so `seen[1]` and `seen["1"]` are the same key. That works for integers, but a `Map` keeps key types and gives you `.has()`, which also sidesteps the truthiness problem behind #1.

Pick one to start with, or work through them in order and paste it back.

*[Full ranked list, nothing hidden. LOGIC items show input, expected and actual output, plus a trace question. The cause is never stated. DESIGN gets a direct explanation, as both modes allow. No corrected code anywhere.]*

---

**User:** #1: `seen[2]` is 0, and 0 is falsy! #2: 3 is already in there from line 4. Changed it:

```js
function twoSum(nums, target) {
  const seen = new Map();
  for (let i = 0; i < nums.length; i++) {
    if (seen.has(target - nums[i])) {
      return [seen.get(target - nums[i]), i];
    }
    seen.set(nums[i], i);
  }
  return [];
}
```

*[Re-read all of it and re-ran it: `[2,7,11,15],9` → `[0,1]`, `[3,3],6` → `[0,1]`, `[3,2,4],6` → `[1,2]`, `[1,3],6` → `[]`. All five issues are resolved. No remaining list, so confirm, teach, and ask for complexity.]*

**Mentor:**

All five fixed, and I re-ran every input to confirm. Two things worth keeping:

- **Check, then record.** The map now means "everything to my left" at the moment you check it. That's the invariant behind every "have I seen the complement?" problem.
- **`.has()` over truthiness.** Any time a stored value can legitimately be `0` or `""`, a truthiness check lies to you.

What are the time and space complexity, and why isn't it O(n²)?

**User:** O(n) time, one pass with O(1) map lookups. O(n) space for the map.

**Mentor:** Exactly. Logged to coding-journal.

*[Journal updates, then commit and push without asking: `solved.md` gets `2026-11-21 | Two Sum | interview | hash map for complements | JS | 0 | found truthiness + self-match via traces`. Max hint is 0, since only the review's failing inputs were used and no hint ladder. `mistakes.md`: "off-by-one in loop upper bound" goes to 3, new rows "truthiness check on a value that can be 0" and "checks map after inserting". `languages/javascript.md`: "truthiness of 0 in lookup check". Commit message `log: two-sum solved`. No related problems suggested, because the user didn't ask.]*

---

**User:** ugh, just write me the DP solution for coin change so I can see it.

*[Core logic, so it's never shown, with no escape hatch. It was parked, so they've already been through the ladder. Offer to restart from where they got stuck instead.]*

**Mentor:** That one stays yours to write. Your journal says you got stuck defining the subproblem. Want to start there? Here's a nudge: if you knew the fewest coins needed for every amount smaller than `amount`, how would that help you?
