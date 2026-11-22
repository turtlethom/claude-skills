# JavaScript / TypeScript pitfalls

General traps to check in JS/TS code. The user's personal traps live in the journal's `languages/javascript.md`.

## Equality and types
- `==` coerces types (`"5" == 5`, `null == undefined`, `[] == false` are all true). Use `===`.
- `NaN !== NaN`. Use `Number.isNaN(x)`, not `x === NaN`.
- `typeof null === "object"`. `typeof []` is `"object"` too, so use `Array.isArray`.
- Truthiness: `0`, `""`, `NaN`, `null`, `undefined`, and `false` are falsy. `if (count)` skips a valid `0`. `if (index)` misses index 0.
- `||` vs `??`: `x || 10` replaces `0` and `""`. `x ?? 10` replaces only `null` and `undefined`.

## Numbers
- All numbers are 64-bit floats. Integers are exact only up to `Number.MAX_SAFE_INTEGER` (2^53 − 1). Use `BigInt` beyond that (e.g. large products or factorials).
- No integer division: `7 / 2 === 3.5`. Use `Math.floor(a / b)` (or `Math.trunc` for negatives toward zero). Binary search midpoint: `Math.floor((lo + hi) / 2)` or `(lo + hi) >> 1` (`>>` only up to 2^31).
- `0.1 + 0.2 !== 0.3`. Compare floats with a tolerance.
- `parseInt("08abc")` returns 8 silently, and `parseInt(x)` without a radix is risky. `Number("")` is `0`.

## Arrays
- `.sort()` with no comparator sorts **as strings**: `[10, 9, 1].sort()` → `[1, 10, 9]`. Use `.sort((a, b) => a - b)`.
- `.sort()` and `.reverse()` **mutate** the array and return it. `toSorted()` and `toReversed()` (ES2023) don't.
- `new Array(3).fill([])` puts **one shared** array in every slot. Use `Array.from({ length: 3 }, () => [])`. Same trap for 2D grids.
- `arr.length = 0` clears the array in place, which affects every reference to it.
- `for...in` loops over **keys as strings** (and inherited properties). Use `for...of` for values.
- `.shift()` is O(n). For a BFS queue on large input, use an index pointer or a deque.
- `.includes()` and `.indexOf()` are O(n). Repeated lookups need a `Set` or `Map`.
- `.splice()` mutates and is O(n). `.slice()` copies.
- `arr[-1]` is `undefined`, not the last element. Use `arr.at(-1)` or `arr[arr.length - 1]`.

## Objects, Map, and Set
- Plain object keys are always strings: `obj[1]` and `obj["1"]` are the same key. `Map` keeps key types.
- `Set`/`Map` compare objects and arrays **by reference**: `new Set([[1, 2]]).has([1, 2])` is `false`. Use a string key such as `` `${r},${c}` `` for coordinates.
- `obj.hasOwnProperty`/`in` vs a truthiness check: `if (counts[x])` fails when the count is 0.
- Spread and `Object.assign` copy only one level deep. Nested objects stay shared. Use `structuredClone` for a deep copy.

## Strings
- Strings are immutable. `+=` in a loop is usually fine in modern engines, but building with an array and `.join("")` is clearer for big outputs.
- `str.length` counts UTF-16 code units: emoji count as 2. `[...str]` splits by code point.
- `.split("")` breaks emoji and other characters outside the Basic Multilingual Plane.
- Comparing strings with `<` is lexicographic by code unit: `"Z" < "a"` is true, and `"10" < "9"` is true.

## Functions and scope
- `var` is function-scoped and hoisted, which causes the classic closure-in-loop bug. Use `let`/`const`.
- `const` stops reassignment, not mutation: a `const` array can still be pushed to.
- An arrow function with braces needs `return`: `x => { x * 2 }` returns `undefined`.
- Default parameters are evaluated per call, so unlike Python, `function f(a = [])` is safe.
- Recursion depth: roughly 10k frames, depending on the engine. Deep DFS on large or skewed input can throw `RangeError`. Consider an explicit stack.

## Async (project mode)
- A missing `await` means you get a pending Promise, not the value. Conditions on it are always truthy.
- `forEach` doesn't wait for async callbacks. Use `for...of` with `await`, or `Promise.all`.
- An unhandled rejection is easy to miss. Every `await` chain needs a `try/catch` or a `.catch` somewhere sensible.

## TypeScript
- `as` casts silence the compiler without checking anything at runtime.
- `any` spreads silently. Prefer `unknown` and narrow it.
- Non-null assertion `x!` crashes at runtime if `x` is actually null.
- Optional properties (`a?: T`) are `T | undefined`. Handle the `undefined` case before using it.
- Types disappear at runtime, so data from the network or user input needs runtime validation.
