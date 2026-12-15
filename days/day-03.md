[← Day 02](day-02.md) | [Index](../README.md) | [Day 04 →](day-04.md)

# Day 03 — List Comprehensions & `zip`

- **Phase:** 1 — Core Foundations, Recursion, Pattern Matching & Typeclasses
- **Syllabus:** Week 2 (Lecture 6, Lab 2 + Solution)
- **Slides & PDFs:** [Haskell_Lecture_6.pdf](../slides/Week%202%20Lectures/Haskell_Lecture_6.pdf), [Week_2_Lab_2.pdf](../slides/Week%202%20Lectures/Week_2_Lab_2.pdf), [Week_2_Lab_2_Solution.pdf](../slides/Week%202%20Lectures/Week_2_Lab_2_Solution.pdf)
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) (§§2.4, 6.1)
- **Target Time:** 1.5–2 hours

---

## 1. Reading Material

- **Course Slides & Labs:**
  - [Haskell_Lecture_6.pdf](../slides/Week%202%20Lectures/Haskell_Lecture_6.pdf) — Set-builder syntax, multiple & dependent generators, guards, nested comprehensions, `String` comprehensions, `fst`/`snd`, `zip`.
  - [Week_2_Lab_2.pdf](../slides/Week%202%20Lectures/Week_2_Lab_2.pdf) & [Week_2_Lab_2_Solution.pdf](../slides/Week%202%20Lectures/Week_2_Lab_2_Solution.pdf) — Pythagorean triples, dot product with `zip`, comprehension debugging.
- **Supplementary Reading (Optional):**
  - *Programming in Haskell* (Hutton, 2nd ed.): Ch. 5 (List Comprehensions).
  - *Learn You a Haskell for Great Good!* (LYAH): Ch. 1 (*I'm a list comprehension*, *Tuples*).

---

## 2. How It Works

### Set-Builder Syntax
Haskell list comprehensions mirror mathematical set notation $\{ f(x) \mid x \in A,\; P(x) \}$:
```haskell
[outputExpr | generator1, generator2, ..., guard1, guard2, ...]
```
- **Generator (`x <- xs`):** Draws each element `x` from list `xs` in order.
- **Guards / Predicates:** Boolean expressions separated by commas (combined with implicit logical `&&`):
  ```haskell
  [x | x <- [10..20], x /= 13, x /= 15, x /= 19]
  -- [10,11,12,14,16,17,18,20]
  ```
- **`if ... then ... else ...` in output:** Since `if/then/else` is an expression, it works cleanly in the output slot:
  ```haskell
  boomBangs :: [Int] -> [String]
  boomBangs xs = [if x < 10 then "BOOM!" else "BANG!" | x <- xs, odd x]
  ```
- **Wildcard `_`:** When you only care about iteration count, discard values with `_`:
  ```haskell
  length' :: [a] -> Int
  length' xs = sum [1 | _ <- xs]
  ```

### Multiple, Dependent & Nested Generators
- **Later generators vary faster** (just like nested `for` loops where the rightmost generator is the innermost loop):
  ```haskell
  [(x, y) | x <- [1, 2, 3], y <- [4, 5]]
  -- [(1,4),(1,5),(2,4),(2,5),(3,4),(3,5)]
  ```
- **Dependent generators:** Later generators can reference variables bound by earlier generators:
  ```haskell
  [(x, y) | x <- [1..3], y <- [x..3]]
  -- [(1,1),(1,2),(1,3),(2,2),(2,3),(3,3)]
  ```
  Putting the dependent generator *first* (`[ (x, y) | y <- [x..3], x <- [1..3] ]`) fails with `Variable not in scope: x`.
- **Strings as `[Char]`:** Comprehensions filter and transform strings directly:
  ```haskell
  removeNonUppercase :: String -> String
  removeNonUppercase st = [c | c <- st, c `elem` ['A'..'Z']]
  ```
- **Nested comprehensions:** Preserve outer list structure while transforming/filtering each inner list:
  ```haskell
  [[x | x <- xs, even x] | xs <- [[1,3,5,2,3,1,2,4,5],[1,2,3,4,5,6,7,8,9]]]
  -- [[2,2,4],[2,4,6,8]]
  ```

### Tuples (`fst`/`snd`) & `zip`
- `fst :: (a, b) -> a` and `snd :: (a, b) -> b` extract components of **2-tuples (pairs) only**—they do not work on 3-tuples.
- **`zip :: [a] -> [b] -> [(a, b)]`** pairs corresponding elements from two lists:
  - Stops at the **shorter** list: `zip [1, 2, 3] ["a", "b"] == [(1, "a"), (2, "b")]`.
  - Works seamlessly with infinite lists thanks to laziness: `zip [1..] ["apple", "orange", "cherry"]`.
- **Adjacent-pair idiom (`zip xs (drop 1 xs)` or `zip xs (tail xs)`):**
  - Comparing adjacent elements without out-of-bounds errors:
    `isStrictlyIncreasing xs = and [x < y | (x, y) <- zip xs (drop 1 xs)]`
    (Using `drop 1 xs` instead of `tail xs` is completely safe on `[]`, though `zip` also matches `[]` first.)
- **Dot product:** `scalarproduct xs ys = sum [x * y | (x, y) <- zip xs ys]`.

### Key Tricks for Today's Practice
- **Ordered vs Unordered Pythagorean Triples:**
  - `Day03.pyths n` expects **all** triples `(x, y, z)` in `[1..n]` satisfying $x^2 + y^2 = z^2$ (including both `(3,4,5)` and `(4,3,5)`).
  - By contrast, the Lecture 6 right-triangle quiz restricted `a <= b <= c` via dependent generators (`c <- [1..10], b <- [1..c], a <- [1..b]`) to avoid swapped duplicates. Read the spec carefully!
- **Proper factors for `perfects`:** A number $x$ is perfect if the sum of its *proper* divisors (excluding $x$ itself) equals $x$: generate candidates from `[1 .. x `div` 2]`.
- **Safe `transpose`:** Handle both `transpose [] = []` and `transpose ([]:_) = []` before taking `[head r | r <- rows] : transpose [tail r | r <- rows]`.
- **Reusing `grid` inside `square`:** `square n = [(x, y) | (x, y) <- grid n n, x /= y]` filters out the diagonal in one line.

---

## 3. Practice Questions

> **Starter File:** [Day03.hs](../practise/Day03.hs) | **Run Tests:** `./tests/run_day.sh 03`

0. **Predict Before Running:** Without opening GHCi, predict the exact output (or error) of:
   - `[(x, y) | x <- [1, 2], y <- ['a', 'b']]`
   - `[(x, y) | y <- [x..3], x <- [1..3]]`
   - `zip [1..] ["hi", "bye"]`
   - `[(a, b, c) | c <- [1..10], b <- [1..c], a <- [1..b], a^2 + b^2 == c^2, a + b + c == 24]`
   - `and [x < y | (x, y) <- zip [] (drop 1 [])]`
   <details>
   <summary>Prediction Answers</summary>

   - `[(1,'a'),(1,'b'),(2,'a'),(2,'b')]` (later generator `y` varies faster).
   - Compile error: `Variable not in scope: x` (`y <- [x..3]` cannot appear before `x <- [1..3]`).
   - `[(1,"hi"),(2,"bye")]` (`zip` stops at the finite shorter list).
   - `[(6,8,10)]` (Lecture 6 right-triangle puzzle).
   - `True` (`zip [] []` is `[]`, and `and []` is `True`).

   </details>

1. **Grid & Pythagorean Triples ([Day03.hs](../practise/Day03.hs)):**
   - Implement `grid :: Int -> Int -> [(Int, Int)]` returning all `(x, y)` with `0 <= x <= m`, `0 <= y <= n`.
   - Implement `square :: Int -> [(Int, Int)]` using `grid` (all `(x, y)` in `0..n` except the diagonal `x == y`).
   - Implement `pyths :: Int -> [(Int, Int, Int)]` for `1 <= x, y, z <= n` with $x^2 + y^2 = z^2$.
2. **Factors & Perfect Numbers ([Day03.hs](../practise/Day03.hs)):**
   - Write a helper `factors :: Int -> [Int]` for proper divisors of `n`, then use it to implement `perfects :: Int -> [Int]` returning all perfect numbers up to `n`.
3. **Pairing with `zip` ([Day03.hs](../practise/Day03.hs)):**
   - Implement `scalarproduct :: [Int] -> [Int] -> Int` (dot product).
   - Implement `isStrictlyIncreasing :: Ord a => [a] -> Bool` using `zip` and `drop 1`.
   - Implement `countDiffs :: Eq a => [a] -> [a] -> Int` counting positions where two strings/lists differ.
4. **Matrix Transpose ([Day03.hs](../practise/Day03.hs)):**
   - Implement `transpose :: [[a]] -> [[a]]` using list comprehensions `[head r | r <- rows]` and `[tail r | r <- rows]` (handle empty inputs safely).
5. **Debug the Broken Code:** Fix all errors in the comprehension snippet below:
   ```haskell
   badSquares xs = [x ^ 2 | x <- xs, even xs]
   badDep        = [(x, y) | y <- [x..3], x <- [1..3]]
   badTriple     = fst (1, 2, 3)
   ```
- **Edge Cases to Test:** `scalarproduct [] []`, `isStrictlyIncreasing []`, `isStrictlyIncreasing [5]`, `isStrictlyIncreasing [1,2,2,3]`, `transpose []`, `transpose [[], []]`, `countDiffs "abc" "abcdef"`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> pyths 10
[(3,4,5),(4,3,5),(6,8,10),(8,6,10)]
> perfects 500
[6,28,496]
> scalarproduct [1, 2, 3] [4, 5, 6]
32
> isStrictlyIncreasing [1, 2, 5, 9]
True
> isStrictlyIncreasing [1, 2, 2, 3]
False
> countDiffs "cat" "cut"
1
> transpose [[1, 2, 3], [4, 5, 6]]
[[1,4],[2,5],[3,6]]
> grid 1 2
[(0,0),(0,1),(0,2),(1,0),(1,1),(1,2)]
> square 2
[(0,1),(0,2),(1,0),(1,2),(2,0),(2,1)]
```

Run automated tests:
```bash
./tests/run_day.sh 03
# Day03: ALL 12 PASSED
```

</details>

<details>
<summary>Solutions</summary>

```haskell
module Day03 where

pyths :: Int -> [(Int, Int, Int)]
pyths n =
  [ (x, y, z)
  | x <- [1..n]
  , y <- [1..n]
  , z <- [1..n]
  , x * x + y * y == z * z
  ]

factors :: Int -> [Int]
factors n = [x | x <- [1..n `div` 2], n `mod` x == 0]

perfects :: Int -> [Int]
perfects n = [x | x <- [1..n], sum (factors x) == x]

scalarproduct :: [Int] -> [Int] -> Int
scalarproduct xs ys = sum [x * y | (x, y) <- zip xs ys]

isStrictlyIncreasing :: Ord a => [a] -> Bool
isStrictlyIncreasing xs = and [x < y | (x, y) <- zip xs (drop 1 xs)]

countDiffs :: Eq a => [a] -> [a] -> Int
countDiffs xs ys = length [() | (x, y) <- zip xs ys, x /= y]

transpose :: [[a]] -> [[a]]
transpose []     = []
transpose ([]:_) = []
transpose rows   = [head r | r <- rows] : transpose [tail r | r <- rows]

grid :: Int -> Int -> [(Int, Int)]
grid m n = [(x, y) | x <- [0..m], y <- [0..n]]

square :: Int -> [(Int, Int)]
square n = [(x, y) | (x, y) <- grid n n, x /= y]
```

**Debug Fixes:**
```haskell
badSquares :: Integral a => [a] -> [a]
badSquares xs = [x ^ (2 :: Int) | x <- xs, even x]

fixedDep :: [(Int, Int)]
fixedDep = [(x, y) | x <- [1..3], y <- [x..3]]

fixedTriple :: Int
fixedTriple = let (a, _, _) = (1, 2, 3) in a
```

</details>
