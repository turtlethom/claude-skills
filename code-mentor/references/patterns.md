# Patterns and data structures: when to use what

Use this to guide the user with **questions** toward recognizing the pattern. Name a pattern only at hint level 3 or higher, or when they ask a concept question directly. Use these pattern names in the journal's `solved.md` so mastery counts stay consistent.

Each entry: **signals** in the problem → the **guiding question** to ask → the **why** to explain once they get there.

## Data structures

| Structure | Use when you need… | Key costs | Guiding question |
|---|---|---|---|
| **Array / list** | Indexed access, iteration in order | access O(1), insert/delete middle O(n), search O(n) | "Do you need to look things up by position or by value?" |
| **Hash map / dict** | Lookup by key, counting, "have I seen X and where?" | avg O(1) get/put, no order | "Are you searching for something you've already passed?" |
| **Hash set** | Membership only, deduplication | avg O(1) add/contains | "Do you need the value's details, or only whether it exists?" |
| **Stack** | Most recent first: matching brackets, undo, DFS, "next greater element" | push/pop O(1) | "Does the most recent unresolved thing get resolved first?" |
| **Queue / deque** | First in, first out: BFS, sliding-window max, scheduling | O(1) at both ends (deque) | "Do you process things in the order they arrived?" |
| **Heap / priority queue** | Repeatedly get the min/max; top-k; merge k sorted | push/pop O(log n), peek O(1) | "Do you keep needing the current smallest or largest item?" |
| **Sorted structure / BST** | Ordered data with inserts; floor/ceiling queries | O(log n) ops | "Do you need order *and* frequent inserts?" |
| **Trie** | Prefix queries over many strings | O(length of word) | "Are many words sharing prefixes and being searched by prefix?" |
| **Union-Find** | Dynamic connectivity, grouping, cycle detection in undirected graphs | ~O(1) amortized | "Are you repeatedly merging groups and asking if two items are in the same group?" |
| **Graph (adjacency list)** | Relationships, dependencies, networks, grids | depends on traversal | "Can you draw this as dots and arrows?" |

## Algorithmic patterns

**Two pointers**
- Signals: sorted array; pair/triplet with a target sum; palindrome; remove duplicates in place; merge two sorted lists
- Ask: "If the array is sorted and your sum is too big, which pointer should move?"
- Why: sorted order lets each comparison rule out a whole range, turning O(n²) into O(n)

**Sliding window**
- Signals: "contiguous subarray/substring", "longest/shortest … such that", "at most k"
- Ask: "When you move the start forward by one, do you have to recompute everything, or can you update?"
- Why: reuse the previous window's work and add/remove one element at a time → O(n)

**Prefix sums**
- Signals: many range-sum queries; "subarray sum equals k" (often prefix sum + hash map)
- Ask: "Could you express the sum of `i..j` using two sums that both start at index 0?"
- Why: precompute once in O(n), answer each range in O(1)

**Hash map for complements / counts**
- Signals: "two numbers that add to", anagrams, frequency, first unique
- Ask: "For the current element, what other value would complete the answer, and how fast can you check if you've seen it?"

**Binary search**
- Signals: sorted input; "minimum value such that…"; monotonic yes/no condition; O(log n) required
- Ask: "If an answer of x works, does every answer larger than x also work?" (binary search on the answer)
- Why: each step halves the search space

**BFS**
- Signals: shortest path in an unweighted graph or grid; level-by-level; "minimum number of steps"
- Ask: "Do you want the *fewest* steps? What order explores closest-first?"

**DFS / backtracking**
- Signals: all combinations/permutations/subsets; explore every path; connected components; "generate all"
- Ask: "At each step, what choices do you have, and how do you undo a choice?"
- Why: build candidates incrementally and abandon dead ends early

**Dynamic programming**
- Signals: "number of ways", "min/max cost", choices at each step, and brute-force recursion recomputes the same subproblems
- Ask: "Draw the recursion tree for a small input. Do you see the same call twice?" then "What's the smallest version of this problem you can answer directly?"
- Why: overlapping subproblems + optimal substructure → cache results (memoization top-down or a table bottom-up)
- Teach in order: recursive brute force → add memo → (optional) bottom-up table → (optional) space optimization

**Greedy**
- Signals: intervals, scheduling, "minimum number of …", a locally best choice seems obvious
- Ask: "Can you think of an input where taking the best choice right now leads to a worse total?" (If they can't, and can argue why, greedy may work.)
- Why: works only when a local choice never blocks a better global result, so always ask for the argument

**Monotonic stack**
- Signals: "next greater/smaller element", stock span, largest rectangle in a histogram
- Ask: "Once you find a bigger element, do the smaller ones before it still matter?"

**Heap / top-k**
- Signals: "k largest/smallest/most frequent", "kth", merge k sorted lists, running median
- Ask: "Do you need everything sorted, or only the best k?"
- Why: a heap of size k gives O(n log k) instead of O(n log n)

**Topological sort**
- Signals: dependencies, prerequisites, build order, "is it possible to finish all"
- Ask: "Which tasks can start right now, with nothing blocking them?"

**Intervals**
- Signals: overlapping ranges, meeting rooms, merge intervals
- Ask: "If you sorted by start time, what would you only need to compare each interval against?"

## From constraints to target complexity

| n up to | Target | Typical approaches |
|---|---|---|
| ~10–20 | O(2ⁿ), O(n!) | backtracking, bitmask |
| ~500 | O(n³) | triple loop, interval DP |
| ~5,000 | O(n²) | double loop, 2D DP |
| ~10⁵–10⁶ | O(n log n) / O(n) | sorting, heap, two pointers, sliding window, hashing |
| ~10⁹+ | O(log n) / O(1) | binary search, math |

Ask the user to make this estimate themselves. It's one of the strongest hints toward the intended approach.
