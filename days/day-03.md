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

### Key Tricks for Today's Practice
- **Helper generators keep comprehensions readable:** For `perfects`, factor out `factors n = [x | x <- [1..n-1], n `mod` x == 0]` first, then filter `sum (factors x) == x`.
- **Adjacent-pair template:** `zip xs (drop 1 xs)` checks every adjacent pair `(x, y)` with `and [x < y | (x, y) <- ...]` without crashing on empty lists.
- **Counting mismatches:** Pair both lists with `zip xs ys` and count `[() | (x, y) <- zip xs ys, x /= y]`.
- **Desugaring nested generators:** Two generators `x <- xs, y <- ys` equal `concat [[(x, y) | y <- ys] | x <- xs]` (outer generator on the outer comprehension!).
- **Matrix `transpose` trick:** Each row of the transposed matrix is `[head r | r <- m]`; recurse on `[tail r | r <- m]` and stop when `m` is `[]` or any row is empty (`([]:_)`).
- **Filtering a helper grid:** Reuse `grid n n` as a generator inside `square n` and add the guard `x /= y`.

---

## 3. Practice Questions

> **Starter File:** [Day03.hs](../practise/Day03.hs) | **Run Tests:** `./tests/run_day.sh 03`

0. **Predict Before Running:**
   - What does `[(x, y) | x <- [1,2], y <- [x..2]]` evaluate to?
   - What does `zip [1,2,3] ['a','b']` return?
   - Why does `[x | x <- [1,2], x <- [2,3]]` return `[2,3,2,3]` instead of `[2]`?
   <details>
   <summary>Prediction Answers</summary>

   - `[(1,1),(1,2),(2,2)]`.
   - `[(1,'a'),(2,'b')]` (`zip` stops at the shorter list).
   - The second `x <- [2,3]` **shadows** the first `x` instead of comparing equality.

   </details>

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
5. **Debug the Broken Code:** Why does this crash on `[]`, and why does `positionsBad` skip `'a'` at index `0`?
   ```haskell
   incCheck xs = and [x < y | (x, y) <- zip (tail xs) xs]
   positionsBad x xs = [i | (y, i) <- zip xs [1..], y == x]
   ```
   <details>
   <summary>Debug Fix</summary>

   - `zip (tail xs) xs` evaluates its first argument `(tail xs)` first when matching `[]`, crashing on `[]`! Use `zip xs (drop 1 xs)` so `xs` is matched first safely.
   - `zip xs [1..]` is 1-indexed; use `[0..]` for 0-based positions.

   </details>

- **Edge Cases to Test:** Empty lists on `scalarproduct [] []`, `isStrictlyIncreasing []`, and `transpose []`; duplicate values in `isStrictlyIncreasing [1,2,2,3]` (`False`!).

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

<details>
<summary>Solutions</summary>

1. **Classic List Comprehensions:**
   ```haskell
   pyths :: Int -> [(Int, Int, Int)]
   pyths n = [(x, y, z) | x <- [1..n], y <- [1..n], z <- [1..n], x*x + y*y == z*z]

   factors :: Int -> [Int]
   factors n = [x | x <- [1..n-1], n `mod` x == 0]

   perfects :: Int -> [Int]
   perfects n = [x | x <- [1..n], sum (factors x) == x]
   ```
2. **`zip` Idioms:**
   ```haskell
   scalarproduct :: [Int] -> [Int] -> Int
   scalarproduct xs ys = sum [x * y | (x, y) <- zip xs ys]

   isStrictlyIncreasing :: Ord a => [a] -> Bool
   isStrictlyIncreasing xs = and [x < y | (x, y) <- zip xs (drop 1 xs)]

   countDiffs :: Eq a => [a] -> [a] -> Int
   countDiffs xs ys = length [() | (x, y) <- zip xs ys, x /= y]
   ```
3. **Nested Comprehensions:**
   ```haskell
   nestedPairs :: [(Int, Int)]
   nestedPairs = concat [[(x, y) | y <- [3, 4]] | x <- [1, 2]]

   transpose :: [[a]] -> [[a]]
   transpose []     = []
   transpose ([]:_) = []
   transpose m      = [head r | r <- m] : transpose [tail r | r <- m]
   ```
4. **Word/Grid Problem:**
   ```haskell
   grid :: Int -> Int -> [(Int, Int)]
   grid m n = [(x, y) | x <- [0..m], y <- [0..n]]

   square :: Int -> [(Int, Int)]
   square n = [(x, y) | (x, y) <- grid n n, x /= y]
   ```

**Alternative Solutions (Direct Recursion, without list comprehensions/`zip`/`sum`/`and`/`head`/`tail`):**
```haskell
{-# LANGUAGE BangPatterns #-}

pythsRec :: Int -> [(Int, Int, Int)]
pythsRec n = goX 1
  where
    goX x
      | x > n     = []
      | otherwise = goY x 1 ++ goX (x + 1)
    goY x y
      | y > n     = []
      | otherwise = goZ x y 1 ++ goY x (y + 1)
    goZ x y z
      | z > n            = []
      | x*x + y*y == z*z = (x, y, z) : goZ x y (z + 1)
      | otherwise        = goZ x y (z + 1)

perfectsRec :: Int -> [Int]
perfectsRec n = go 1
  where
    sumFactors k = factorLoop 1
      where
        factorLoop d
          | d >= k         = 0
          | k `mod` d == 0 = d + factorLoop (d + 1)
          | otherwise      = factorLoop (d + 1)
    go x
      | x > n             = []
      | sumFactors x == x = x : go (x + 1)
      | otherwise         = go (x + 1)

scalarproductRec :: [Int] -> [Int] -> Int
scalarproductRec xs ys = go 0 xs ys
  where
    go !acc (a:as) (b:bs) = go (acc + a * b) as bs
    go !acc _      _      = acc

isStrictlyIncreasingRec :: Ord a => [a] -> Bool
isStrictlyIncreasingRec (x:y:xs) = x < y && isStrictlyIncreasingRec (y:xs)
isStrictlyIncreasingRec _        = True

countDiffsRec :: Eq a => [a] -> [a] -> Int
countDiffsRec xs ys = go 0 xs ys
  where
    go !acc (a:as) (b:bs) = go (if a /= b then acc + 1 else acc) as bs
    go !acc _      _      = acc

transposeRec :: [[a]] -> [[a]]
transposeRec []     = []
transposeRec ([]:_) = []
transposeRec m      = firstCol m : transposeRec (restCols m)
  where
    firstCol []         = []
    firstCol ((x:_):rs) = x : firstCol rs
    firstCol ([]:_)     = []
    restCols []         = []
    restCols ((_:xs):rs)= xs : restCols rs
    restCols ([]:_)     = []

gridRec :: Int -> Int -> [(Int, Int)]
gridRec m n = goX 0
  where
    goX x | x > m     = []
          | otherwise = goY x 0 ++ goX (x + 1)
    goY x y | y > n     = []
            | otherwise = (x, y) : goY x (y + 1)

squareRec :: Int -> [(Int, Int)]
squareRec n = filterDiag (gridRec n n)
  where
    filterDiag [] = []
    filterDiag ((x, y):ps)
      | x /= y    = (x, y) : filterDiag ps
      | otherwise = filterDiag ps
```

</details>
