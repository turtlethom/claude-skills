# Review checklist

Go through this privately on every review. It's an inventory aid, not something to show the user. Present only the top one or two findings.

## Edge cases by input type

**Arrays / lists**
- Empty · one element · two elements (where many off-by-one bugs show up)
- All elements equal · duplicates · already sorted · reverse sorted
- Negative numbers · zero · very large values
- Target at index 0 / at the last index / not present

**Strings**
- Empty string · one character · all the same character
- Case sensitivity · whitespace (leading, trailing, multiple spaces) · punctuation
- Unicode / multi-byte characters if the language treats them specially
- Palindromes of odd vs. even length

**Numbers**
- 0 · 1 · negative · minimum/maximum of the type
- Integer overflow (Java/C/C++/Go: `int` vs `long`; `mid = (lo + hi) / 2` can overflow → `lo + (hi - lo) / 2`)
- Integer vs. float division (`/` vs `//` in Python, int division truncation in Java/C)
- Floating-point equality comparisons

**Linked lists**
- Empty (head is null) · one node · two nodes
- Operation on the head or the tail · cycles
- Losing the reference to the rest of the list before reassigning `next`

**Trees / graphs**
- Empty tree · single node · skewed tree (effectively a linked list → recursion depth)
- Disconnected graph · self-loops · cycles (missing `visited` set)
- Duplicate values in a BST

**Matrices / grids**
- 0×0 · 1×1 · 1×n · n×1 · non-square
- Bounds checks before indexing neighbors · revisiting cells

## Common logic pitfalls

**Loops and indices**
- Off-by-one in bounds: `<` vs `<=`, `range(n)` vs `range(n + 1)`, `len - 1`
- Loop variable never changes (infinite loop), or two-pointer loop where neither pointer moves on some branch
- Modifying a collection while iterating over it
- Using the loop variable after the loop and assuming its final value

**State and references**
- Mutable default arguments (Python `def f(x=[])`)
- Aliasing: `row = [[0] * n] * m` creates m references to the *same* row; copying a list of lists shallowly
- Forgetting to reset an accumulator between outer-loop iterations
- Comparing references vs. values (`==` vs `.equals()` in Java, `is` vs `==` in Python)

**Conditions and returns**
- `=` vs `==`; `and`/`or` precedence; De Morgan mistakes when negating conditions
- Return inside the loop that exits on the first iteration
- Missing return on some path (returns `None` / undefined)
- Early exit that skips required cleanup or a final check (e.g. not processing the last group after the loop)

**Recursion**
- Missing or wrong base case
- Not returning the recursive call's result
- Recursion depth on large/skewed input (Python's default limit ~1000)
- Recomputing overlapping subproblems → needs memoization

**Binary search**
- `lo <= hi` vs `lo < hi` mismatched with `hi = mid` vs `hi = mid - 1` (infinite loop or skipped element)
- Which side to return when the target is absent

**Hash maps / sets**
- Checking the map *after* inserting the current element (e.g. two-sum matching an element with itself)
- Using an unhashable or mutable key
- Relying on iteration order the language doesn't guarantee

**Sorting**
- Sorting mutates the input when the caller didn't expect it
- Comparator that isn't consistent (Java `a - b` overflow)
- Forgetting that sorting costs O(n log n) in the complexity analysis

## Complexity check
- What is n, per the constraints? Roughly 10^8 simple operations per second is the budget.
  - n ≤ 20 → exponential OK · n ≤ 10^3 → O(n²) OK · n ≤ 10^5–10^6 → need O(n log n) or O(n)
- Hidden costs: `x in list` is O(n); string concatenation in a loop can be O(n²); slicing copies; `list.pop(0)` is O(n) (use a deque)
- Space: recursion stack counts; copying input counts

## Project-code practices (DESIGN / PRACTICE)
- Names say what something *is* or *does* (`seen`, `left`, `max_len`, not `a`, `temp2`)
- Magic numbers → named constants
- Functions doing one thing; deep nesting → early returns / guard clauses
- Errors handled where they can be handled; no silent `except: pass`
- Input validation at system boundaries (user input, files, network), not everywhere
- Testability: pure functions where possible, side effects at the edges
