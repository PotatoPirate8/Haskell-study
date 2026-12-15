[← Day 06](day-06.md) | [Index](../README.md) | [Day 08 →](day-08.md)

# Day 07 — Currying, Partial Application, `zipWith`, `map`, `filter` & Folds

- **Phase:** 2 — Higher-Order Functions, ADTs, Typeclasses, Trees & Zippers
- **Syllabus:** Week 5 (Lectures 13–15) & Week 6 (Lab 6)
- **Slides & PDFs:** [Haskell_Lecture_13.pdf](../slides/Week%205%20Lectures/Haskell_Lecture_13.pdf), [Haskell_Lecture_14.pdf](../slides/Week%205%20Lectures/Haskell_Lecture_14.pdf), [Haskell_Lecture_15.pdf](../slides/Week%205%20Lectures/Haskell_Lecture_15.pdf), [Week_6_Lab_6.pdf](../slides/Week%206%20Lectures/Week_6_Lab_6.pdf)
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) (§§2.1, 7.2)
- **Target Time:** 2 hours

---

## 1. Reading Material

- **Course Slides & Labs:**
  - [Haskell_Lecture_13.pdf](../slides/Week%205%20Lectures/Haskell_Lecture_13.pdf) — Higher-order functions, currying (`->` right-assoc), partial application, operator sections, `applyTwice`, `pairs`, `sorted`, `positions`, corecursive `subtotal` & `triangular`.
  - [Haskell_Lecture_14.pdf](../slides/Week%205%20Lectures/Haskell_Lecture_14.pdf) — `zipWith`, `flip`, `map`, `filter`, `let ... in`, `quicksort`, `largestDivisible`, `takeWhile`, Collatz `chain` / `numLongChains`.
  - [Haskell_Lecture_15.pdf](../slides/Week%205%20Lectures/Haskell_Lecture_15.pdf) — `foldr` vs `foldl`, tail-recursive folds.
  - [Week_6_Lab_6.pdf](../slides/Week%206%20Lectures/Week_6_Lab_6.pdf) — HOF-only discipline (no explicit recursion or lambdas: `foldr (.) id`, `runLengthEncode`, `evalRPN`, `takeWhileR`, `Data.List.sort`).
- **Supplementary Reading (Optional):**
  - *Programming in Haskell* (Hutton, 2nd ed.): Ch. 7 (Higher-Order Functions).
  - *Learn You a Haskell for Great Good!* (LYAH): Ch. 5 (*Higher order functions*).

---

## 2. How It Works

### Currying, Partial Application & Operator Sections
- **Currying:** Every Haskell function officially takes **one** argument. The arrow `(->)` is **right-associative**, while application is **left-associative**:
  - `multThree :: Num a => a -> a -> a -> a` means `a -> (a -> (a -> a))`.
  - `multThree 2 3 4` parses as `((multThree 2) 3) 4`.
- **Partial Application & Sections:** Supplying fewer arguments returns a new function:
  - `compareWithHundred = compare 100` (eta-reduced!).
  - Operator sections: `(+3)`, `(*2)`, `(>3)`, `(3:)`, `(++ "!")`, ``(`elem` ['a'..'z'])``.
- **Corecursive Streams (`Lecture 13`):**
  ```haskell
  subtotal :: Num a => [a] -> [a]
  subtotal []         = []
  subtotal l@(x : xs) = x : [a + b | (a, b) <- zip xs (subtotal l)]

  triangular :: (Num a, Enum a) => [a]
  triangular = 0 : 1 : [x + y | (x, y) <- zip [2..] (drop 1 triangular)]
  ```
  *(Note: Using `[2..]` requires `Enum a` in addition to `Num a`.)*

### `zipWith`, `flip`, `map`, `filter`, `takeWhile` & Collatz
- **`zipWith :: (a -> b -> c) -> [a] -> [b] -> [c]`:** Combines two lists element-by-element using `f`.
- **`flip :: (a -> b -> c) -> b -> a -> c`:** Swaps the first two arguments of `f`:
  ```haskell
  flip' :: (a -> b -> c) -> b -> a -> c
  flip' f = g
    where g x y = f y x
  ```
  *(Slide typo warning: Lecture 14 p.8 wrote `f x y` in `where`; the correct body is `f y x`!)*
- **`map` & `filter` & `let ... in`:**
  - `quicksort` can partition with `let smallerSorted = quicksort (filter (<= x) xs); biggerSorted = quicksort (filter (> x) xs) in smallerSorted ++ [x] ++ biggerSorted`.
- **`takeWhile` vs `filter` on infinite lists:**
  - `filter (< 10000) [1..]` **never terminates** because `filter` keeps testing `10000, 10001, ...` forever.
  - `takeWhile (< 10000) (filter odd (map (^ (2 :: Int)) [1..]))` stops as soon as the predicate first becomes `False`!
  - *(Slide note: Lecture 14 p.16 had two minor mismatches—code wrote `3892` while prose said `3829`, and `<1000` while prose said `10,000`.)*
- **Collatz `chain`:**
  ```haskell
  chain :: Integral a => a -> [a]
  chain 1 = [1]
  chain n
    | even n    = n : chain (n `div` 2)
    | otherwise = n : chain (n * 3 + 1)
  ```
  *(Slide typo warning: Lecture 14 p.18 wrote signature `a -> a`; the correct signature is `Integral a => a -> [a]`!)*

### `foldr` vs `foldl`
| Fold | Signature | Intuition | Expansion on `[1,2,3]` | Works on Infinite Lists? |
|---|---|---|---|---|
| `foldr` | `(a -> b -> b) -> b -> [a] -> b` | Replaces `(:)` with `f`, `[]` with `v`; callback takes `(\elem acc -> ...)` | `f 1 (f 2 (f 3 v))` | **Yes**, if `f` is lazy in `acc` (e.g. `takeWhileR`) |
| `foldl` | `(b -> a -> b) -> b -> [a] -> b` | Accumulator loop; callback takes `(\acc elem -> ...)` | `f (f (f z 1) 2) 3` | **No** (must traverse entire spine) |

- **`reverseR` vs `reverseL`:** `foldr (\x acc -> acc ++ [x]) []` is $O(n^2)$ due to `(++)`, whereas `foldl (flip (:)) []` prepends with `(:)` in $O(n)$!
- **Lab 6 HOF-only discipline:**
  - `composeAll = foldr (.) id` (right-to-left pipeline: `[f, g, h]` becomes `f . g . h`).
  - `takeWhileR p = foldr (\x acc -> if p x then x : acc else []) []` (stops immediately on infinite lists!).

### Key Tricks for Today's Practice
- **Argument order in folds:** Always check the signature: `foldr` passes `(elem, acc)`, `foldl` passes `(acc, elem)`. Swapping them in `foldl (flip (:)) []` vs `foldr (:) ys xs` is the #1 fold bug.
- **`unfold` (`Day05.hs`):** `unfold p h t x` stops when `p x` is `True`, otherwise emits `h x : unfold p h t (t x)`. For `int2bin`, `int2bin = unfold (== 0) (`mod` 2) (`div` 2)` produces bits least-significant first (`int2bin 13 == [1,0,1,1]`).
- **`luhn` (`Day05.hs`):** Double every second digit *from the right*: `sum (altMap id luhnDouble (reverse digits)) `mod` 10 == 0`.

---

## 3. Practice Questions

> **Starter File:** [Day05.hs](../practise/Day05.hs) | **Run Tests:** `./tests/run_day.sh 05` + Week 6 Lab 6 HOF-only drills (`composeAll`, `runLengthEncode`, `takeWhileR`).

0. **Predict Before Running:** Without GHCi, predict the output of:
   - `foldr (-) 0 [1, 2, 3]` vs `foldl (-) 0 [1, 2, 3]`
   - `take 5 (foldr (\x acc -> if x < 4 then x : acc else []) [] [1..])`
   - `foldr (.) id [(+1), (*2), (^2)] 3`
   - `flip div 2 10`
   - `take 6 triangular`
   <details>
   <summary>Prediction Answers</summary>

   - `foldr (-) 0 [1,2,3] = 1 - (2 - (3 - 0)) = 2`; `foldl (-) 0 [1,2,3] = ((0 - 1) - 2) - 3 = -6`.
   - `[1,2,3]` (terminates because `foldr` short-circuits when `x >= 4` ignores `acc`).
   - `((+1) . (*2) . (^2)) 3 = (3^2) * 2 + 1 = 19`.
   - `10 `div` 2 = 5`.
   - `[0,1,3,6,10,15]`.

   </details>

1. **Comprehensions & Folds ([Day05.hs](../practise/Day05.hs)):** Implement:
   - `compToHOF :: (a -> b) -> (a -> Bool) -> [a] -> [b]` (express `[f x | x <- xs, p x]` using `map` & `filter`).
   - `mapF`, `filterF`, `appendF`, `reverseR` using `foldr`.
   - `reverseL` and `dec2int :: [Int] -> Int` (`dec2int [2,3,4,5] == 2345`) using `foldl`.
2. **`unfold` & `altMap` / `luhn` ([Day05.hs](../practise/Day05.hs)):** Implement `unfold`, `int2bin`, `mapU`, `altMap`, and `luhn`.
3. **Week 6 Lab 6 HOF-Only Drills (Scratch File):** Without explicit recursion, implement:
   - `composeAll :: [a -> a] -> a -> a` (`foldr (.) id`)
   - `takeWhileR :: (a -> Bool) -> [a] -> [a]` (works on `[1..]`)
   - `runLengthEncode :: Eq a => [a] -> [(a, Int)]` (using `foldl`, e.g., `"aaabbc"` $\rightarrow$ `[('a',3),('b',2),('c',1)]`)
4. **Debug the Broken Code:** Spot and fix the 3 bugs (including the Lecture 14 slide typos!):
   ```haskell
   flipBad :: (a -> b -> c) -> b -> a -> c
   flipBad f = g where g x y = f x y

   chainBad :: Integral a => a -> a
   chainBad 1 = [1]
   chainBad n = if even n then n : chainBad (n `div` 2) else n : chainBad (n * 3 + 1)

   oddSqSum = sum (filter (< 10000) (filter odd (map (^2) [1..])))
   ```
- **Edge Cases to Test:** `dec2int [] == 0`, `int2bin 0 == []`, `altMap (+10) (+100) []`, `luhn [1,7,8,4]`, `luhn [4,7,8,3]`, `runLengthEncode ""`, `takeWhileR (< 5) [1..]`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> dec2int [2, 3, 4, 5]
2345
> int2bin 13
[1,0,1,1]
> altMap (+10) (+100) [0, 1, 2, 3, 4]
[10,101,12,103,14]
> luhn [1, 7, 8, 4]
True
> luhn [4, 7, 8, 3]
False
> composeAll [(+1), (*2), (^2)] 3
19
> takeWhileR (< 5) [1..]
[1,2,3,4]
> runLengthEncode "aaabbc"
[('a',3),('b',2),('c',1)]
```

Run automated tests:
```bash
./tests/run_day.sh 05
# Day05: ALL 13 PASSED
```

</details>

<details>
<summary>Solutions</summary>

```haskell
-- Day05.hs
module Day05 where

compToHOF :: (a -> b) -> (a -> Bool) -> [a] -> [b]
compToHOF f p xs = map f (filter p xs)

mapF :: (a -> b) -> [a] -> [b]
mapF f = foldr (\x acc -> f x : acc) []

filterF :: (a -> Bool) -> [a] -> [a]
filterF p = foldr (\x acc -> if p x then x : acc else acc) []

appendF :: [a] -> [a] -> [a]
appendF xs ys = foldr (:) ys xs

reverseR :: [a] -> [a]
reverseR = foldr (\x acc -> acc ++ [x]) []

reverseL :: [a] -> [a]
reverseL = foldl (flip (:)) []

dec2int :: [Int] -> Int
dec2int = foldl (\acc d -> acc * 10 + d) 0

unfold :: (b -> Bool) -> (b -> a) -> (b -> b) -> b -> [a]
unfold p h t x
  | p x       = []
  | otherwise = h x : unfold p h t (t x)

int2bin :: Int -> [Int]
int2bin = unfold (== 0) (`mod` 2) (`div` 2)

mapU :: (a -> b) -> [a] -> [b]
mapU f = unfold null (f . head) tail

altMap :: (a -> b) -> (a -> b) -> [a] -> [b]
altMap _ _ []     = []
altMap f g (x:xs) = f x : altMap g f xs

luhnDouble :: Int -> Int
luhnDouble n = let d = 2 * n in if d > 9 then d - 9 else d

luhn :: [Int] -> Bool
luhn digits = total `mod` 10 == 0
  where
    total = sum (altMap id luhnDouble (reverse digits))
```

**Lab 6 Drills & Debug Fixes:**
```haskell
composeAll :: [a -> a] -> a -> a
composeAll = foldr (.) id

takeWhileR :: (a -> Bool) -> [a] -> [a]
takeWhileR p = foldr (\x acc -> if p x then x : acc else []) []

runLengthEncode :: Eq a => [a] -> [(a, Int)]
runLengthEncode = foldl step []
  where
    step [] x = [(x, 1)]
    step acc x =
      let (ch, cnt) = last acc
      in if x == ch
           then init acc ++ [(ch, cnt + 1)]
           else acc ++ [(x, 1)]

-- Debug fixes:
flipFixed :: (a -> b -> c) -> b -> a -> c
flipFixed f = g where g x y = f y x

chainFixed :: Integral a => a -> [a]
chainFixed 1 = [1]
chainFixed n
  | even n    = n : chainFixed (n `div` 2)
  | otherwise = n : chainFixed (n * 3 + 1)

oddSqSum :: Integer
oddSqSum = sum (takeWhile (< 10000) (filter odd (map (^ (2 :: Int)) [1..])))
```

</details>
