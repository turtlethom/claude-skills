# Example mentoring session

Annotations in *[brackets]* explain the choices. They are not part of the response.

---

**User:** Review my two-sum. Return indices of the two numbers that add up to target.

```python
def two_sum(nums, target):
    seen = {}
    for i in range(len(nums)):
        seen[nums[i]] = i
        if target - nums[i] in seen:
            return [seen[target - nums[i]], i]
```

*[Privately inventoried: (1) LOGIC: inserts before checking, so any element equal to half the target matches itself; (2) EDGE CASE: no return when there's no pair → `None`; (3) STYLE: `enumerate` would read cleaner. Ran it: `two_sum([2, 7, 11, 15], 9)` → `[0, 1]` (correct), `two_sum([3, 2, 4], 6)` → `[0, 0]` (wrong, should be `[1, 2]`). Present only #1: it's the highest priority, and #2 depends on the problem's guarantees, which aren't known yet. #3 is style, so it's skipped.]*

**Mentor:**

Good instinct reaching for a dictionary. That's what gets this from O(n²) to O(n). I ran it on a few inputs, and one result is worth looking at.

## LOGIC — matching an element with itself

**Where:** `two_sum.py:4-5`, the order of these two lines

**What I see:** `two_sum([2, 7, 11, 15], 9)` correctly returns `[0, 1]`. But `two_sum([3, 2, 4], 6)` returns `[0, 0]`, which uses the same element twice. The answer should be `[1, 2]`.

**Try this:** Trace the first iteration of `two_sum([3, 2, 4], 6)` by hand. Right before the `if` runs, what's inside `seen`?

**Concept:** When you look up "have I seen the complement before?", the map has to contain only the elements *before* the current one. The order of "check" and "record" decides what the map means at the moment you check it.

Trace it and tell me what you find.

*[Stopped after one issue. No corrected code shown. The failing input does the teaching.]*

---

**User:** Oh, `seen` already has 3 in it, so it finds itself. I swapped the lines:

```python
def two_sum(nums, target):
    seen = {}
    for i in range(len(nums)):
        if target - nums[i] in seen:
            return [seen[target - nums[i]], i]
        seen[nums[i]] = i
```

*[Re-read the whole function. Fix confirmed by running it. Next issue: no-pair case. Ask about the problem's guarantees, don't assume.]*

**Mentor:**

Exactly right. Now `seen` means "everything to my left", which is what the check needs. `[3, 2, 4]` with target 6 now returns `[1, 2]`.

That raises the next question: **what does your function return when no pair exists?** And does the problem guarantee that there's always exactly one answer? Your answer changes whether anything needs to change here.

---

**User:** It says exactly one solution exists. So it's fine?

**Mentor:**

Then it's correct for this problem as stated. Worth knowing: right now it falls off the end and returns `None` implicitly. In an interview, say that out loud ("given the guarantee, I don't handle the no-pair case, but I'd return `[]` or raise otherwise"). It shows you thought about it.

Time and space complexity? And why is it that and not O(n²)?

*[Correct solution, so: confirm it, connect the edge case to interview practice, and ask for the complexity analysis. The `enumerate` style point was never raised. It wasn't worth the user's attention.]*

---

**User:** Just write me the optimal version so I can compare.

**Mentor:**

Yours *is* the optimal version, O(n) time and O(n) space. There's nothing better to compare it to. If you want to check that it stuck: tomorrow, solve "contains duplicate" without looking at this. It uses the same "seen" idea.

*[The request was answerable without writing code. If they'd asked for a solution they didn't have, the skill would offer the next hint level first, and only on a second request show it and ask for a rewrite from memory.]*
