[← Previous: Day 02](day-02.md) | [Index](../README.md) | [Next: Day 04 →](day-04.md)

# Day 03 — List Comprehensions & `zip`

- **Phase:** 1 — Core Foundations & Fluency
- **Syllabus:** Week 3 (Lectures 7–9, Lab 5–6)
- **Topics:** List Comprehension, Using `zip`
- **Target Time:** 1.5–2 hours

---

## 1. Reading Material

- **Course Notes:** Week 3 Lectures 7–9 (List Comprehension, Using Zip) & Lab 5–6.
- **Supplementary Reading (Optional):**
  - *Programming in Haskell* (Hutton): Ch. 5 (List Comprehensions).
  - *Learn You a Haskell*: Ch. 1 (*I'm a list comprehension*).

---

## 2. How It Works

### List Comprehension Anatomy
A list comprehension builds a new list from existing lists using **generators**, **local bindings**, and **guards**:
```haskell
[ expression | generator1, generator2, guard1, let binding ]
```
- **Execution order matters:** Later generators vary faster than earlier ones (nested loops):
  ```haskell
  [(x, y) | x <- [1, 2], y <- ['a', 'b']]
  -- Result: [(1,'a'), (1,'b'), (2,'a'), (2,'b')]
  ```
- **Dependent generators:** Later generators can depend on variables bound by earlier ones:
  ```haskell
  [(x, y) | x <- [1..3], y <- [x..3]]
  -- Result: [(1,1),(1,2),(1,3),(2,2),(2,3),(3,3)]
  ```
- **Pattern matching inside generators:** Non-matching elements are silently skipped:
  ```haskell
  firsts :: [(a, b)] -> [a]
  firsts ps = [x | (x, _) <- ps]
  ```

### Using `zip` and `zipWith`
`zip :: [a] -> [b] -> [(a, b)]` pairs corresponding elements and stops at the shorter list.
Pairing a list with `tail xs` gives adjacent pairs—one of the cleanest idioms in Haskell:
```haskell
pairs :: [a] -> [(a, a)]
pairs xs = zip xs (tail xs)

sorted :: Ord a => [a] -> Bool
sorted xs = and [x <= y | (x, y) <- pairs xs]

positions :: Eq a => a -> [a] -> [Int]
positions x xs = [i | (y, i) <- zip xs [0..], y == x]
```
Notice how `zip xs [0..]` safely pairs a finite list with an infinite index list `[0..]` because `zip` stops when `xs` ends!

### Common Pitfalls
- **Partial `tail` on empty lists:** `zip [] (tail [])` crashes because `tail []` throws an exception—except wait: in `zip [] (tail [])`, `zip` matches its first argument `[]` *first* and returns `[]` lazily without evaluating `tail []`! Still, `zip xs (drop 1 xs)` is safer if argument order changes or someone evaluates `tail`.
- **Shadowing variables:** Reusing `x` in `[x | x <- xs, x <- ys]` shadows the outer `x` rather than filtering for equality.

---

## 3. Practice Questions

1. **Classic List Comprehensions:**
   - Write `pyths :: Int -> [(Int, Int, Int)]` returning all Pythagorean triples `(x, y, z)` with components in `[1..n]` such that $x^2 + y^2 = z^2$.
   - Write `perfects :: Int -> [Int]` returning all perfect numbers up to `n` (where a number equals the sum of its proper factors).
2. **`zip` Idioms:**
   - Write `scalarproduct :: [Int] -> [Int] -> Int` computing $\sum_i x_i y_i$ using `zip` and a list comprehension.
   - Write `isStrictlyIncreasing :: Ord a => [a] -> Bool` using `zip`.
   - Write `countDiffs :: Eq a => [a] -> [a] -> Int` counting how many positions differ between two equal-length lists.
3. **Nested Comprehensions:**
   - Rewrite `[(x, y) | x <- [1, 2], y <- [3, 4]]` using two nested comprehensions and `concat`.
   - Implement `transpose :: [[a]] -> [[a]]` for a rectangular matrix (hint: combine recursion or list comprehension with `head`/`tail` or indices).
4. **Word/Grid Problem:** Given `grid :: Int -> Int -> [(Int, Int)]` generating all `(x, y)` coordinates from `0` to `m` and `0` to `n`, write `square :: Int -> [(Int, Int)]` excluding the diagonal `x == y`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> pyths 10
[(3,4,5),(4,3,5),(6,8,10),(8,6,10)]
> perfects 500
[6,28,496]
> scalarproduct [1,2,3] [4,5,6]
32
> positions 'a' "banana"
[1,3,5]
```

</details>
