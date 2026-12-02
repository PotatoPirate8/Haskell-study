[← Previous: Day 04](day-04.md) | [Index](../README.md) | [Next: Day 06 →](day-06.md)

# Day 05 — Higher-Order Functions & Folding Lists

- **Phase:** 1 — Core Foundations & Fluency
- **Syllabus:** Week 4 (Lectures 10–12, Lab 7–8)
- **Topics:** Higher-Order Functions, Folding Lists
- **Target Time:** 1.5–2 hours

---

## 1. Reading Material

- **Course Notes:** Week 4 Lectures 10–12 (Higher-Order Functions, Folding Lists) & Lab 7–8.
- **Supplementary Reading (Optional):**
  - *Programming in Haskell* (Hutton): Ch. 7 (Higher-Order Functions).
  - *Learn You a Haskell*: Ch. 5 (*Higher order functions*).

---

## 2. How It Works

### Higher-Order Building Blocks
A higher-order function takes a function as an argument or returns a function.
- `map :: (a -> b) -> [a] -> [b]`
- `filter :: (a -> Bool) -> [a] -> [a]`
- `all`, `any`, `takeWhile`, `dropWhile`
- **Function Composition `(.)` and Application `($)`:**
  ```haskell
  (.) :: (b -> c) -> (a -> b) -> a -> c
  (f . g) x = f (g x)

  -- Point-free pipeline (read right-to-left)
  sumEvenSquares :: [Int] -> Int
  sumEvenSquares = sum . map (^2) . filter even
  ```

### `foldr` vs `foldl` vs `foldl'`
Folding captures the common pattern of recursion over a list:

```haskell
-- foldr replaces (:) with f and [] with v (right-associative)
foldr :: (a -> b -> b) -> b -> [a] -> b
foldr f v []     = v
foldr f v (x:xs) = f x (foldr f v xs)
-- foldr f v [x1, x2, x3] == f x1 (f x2 (f x3 v))

-- foldl accumulates from the left (left-associative)
foldl :: (b -> a -> b) -> b -> [a] -> b
foldl f v []     = v
foldl f v (x:xs) = foldl f (f v x) xs
-- foldl f v [x1, x2, x3] == f (f (f v x1) x2) x3
```

**Exam-Critical Differences:**
1. **Argument order of the combining function:**
   - `foldr`: `\x acc -> ...` (element first, accumulator second)
   - `foldl`: `\acc x -> ...` (accumulator first, element second)
2. **Infinite lists & short-circuiting:**
   - `foldr` works on infinite lists if `f` can return without evaluating its second argument (e.g., `foldr (&&) True (repeat False)` returns `False` immediately).
   - `foldl` **always** traverses to the end `[]` before returning—never works on infinite lists!
3. **Strict left fold:** `Data.List.foldl'` forces the accumulator at each step, avoiding space leaks on large finite lists.

### Key Tricks for Today's Practice
- **Comprehension $\leftrightarrow$ HOF:** Filter first (`filter p xs`), then transform (`map f ...`).
- **`foldr` design recipe:** Replace `[]` with the base value `v` and `(x:acc)` with `f x acc`. Notice `appendF xs ys = foldr (:) ys xs` works because `foldr` replaces `[]` at the end of `xs` with `ys`!
- **Why `reverseL` beats `reverseR`:** `foldr (\x acc -> acc ++ [x]) []` appends to the end at every step ($O(n^2)$), whereas `foldl (\acc x -> x : acc) []` prepends with `(:)` ($O(n)$).
- **Base-10 shift in `dec2int`:** With `foldl`, each new digit `d` shifts the existing accumulator left by one decimal place: `\acc d -> acc * 10 + d`.
- **`unfold` mental model:** Stop when `p x` is `True`; otherwise emit `h x : unfold p h t (t x)`. For `int2bin`, `p = (== 0)`, `h = (`mod` 2)`, `t = (`div` 2)`.
- **Alternating functions (`altMap`):** Simply swap `f` and `g` on the recursive call: `altMap f g (x:xs) = f x : altMap g f xs`! For Luhn, `reverse` the card digits first so "every second digit from the right" lines up cleanly with `altMap id luhnDouble`.

---

## 3. Practice Questions

> **Starter File:** [Day05.hs](../practise/Day05.hs) | **Run Tests:** `./tests/run_day.sh 05`

0. **Predict Before Running:**
   - What is `foldr (-) 0 [1, 2, 3]` vs `foldl (-) 0 [1, 2, 3]`?
   - Does `foldr (||) False (repeat True)` terminate? What about `foldl (||) False (repeat True)`?
   <details>
   <summary>Prediction Answers</summary>

   - `foldr (-) 0 [1,2,3] = 1 - (2 - (3 - 0)) = 2`; `foldl (-) 0 [1,2,3] = ((0 - 1) - 2) - 3 = -6`.
   - `foldr` returns `True` immediately (`True || _` ignores 2nd arg); `foldl` loops forever trying to reach `[]`.

   </details>

1. **Comprehension to HOF:** Rewrite `[f x | x <- xs, p x]` using only `map` and `filter`.
2. **Everything as `foldr`:** Implement these using `foldr` (no explicit recursion):
   - `mapF :: (a -> b) -> [a] -> [b]`
   - `filterF :: (a -> Bool) -> [a] -> [a]`
   - `appendF :: [a] -> [a] -> [a]`
   - `reverseR :: [a] -> [a]` and `reverseL :: [a] -> [a]` (using `foldl`) — compare their time complexities!
   - `dec2int :: [Int] -> Int` converting `[2, 3, 4, 5]` to `2345` using `foldl`.
3. **Unfold Pattern:** Write `unfold :: (b -> Bool) -> (b -> a) -> (b -> b) -> b -> [a]` (stops when predicate is `True`, produces head with `h`, updates seed with `t`), then use `unfold` to implement `int2bin` and `mapU`.
4. **Pipeline Practice:** Write `altMap :: (a -> b) -> (a -> b) -> [a] -> [b]` that alternates applying two functions across a list (`altMap (+10) (+100) [0,1,2,3,4] == [10,101,12,103,14]`), then use it to implement Luhn's card check algorithm.
5. **Debug the Broken Code:** Fix the argument-order / Luhn parity bug:
   ```haskell
   decBad = foldl (\d acc -> acc * 10 + d) 0
   luhnBad xs = sum (altMap id luhnDouble xs) `mod` 10 == 0
   ```
   <details>
   <summary>Debug Fix</summary>

   - In `foldl`, the accumulator comes **first**: `\acc d -> acc * 10 + d`.
   - Luhn doubles every second digit *from the right*; `reverse xs` before `altMap` (e.g., `luhn [1,7,8,4] == True`, `luhn [4,7,8,3] == False`).

   </details>

- **Edge Cases to Test:** Empty list on `dec2int [] == 0`, `mapF`, `filterF`, `altMap`; both valid (`[1,7,8,4]`) and invalid (`[4,7,8,3]`) Luhn card numbers.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> mapF (*2) [1,2,3]
[2,4,6]
> filterF even [1..6]
[2,4,6]
> dec2int [2,3,4,5]
2345
> altMap (+10) (+100) [0,1,2,3,4]
[10,101,12,103,14]
```

</details>

<details>
<summary>Solutions</summary>

1. **Comprehension to HOF:**
   ```haskell
   compToHOF :: (a -> b) -> (a -> Bool) -> [a] -> [b]
   compToHOF f p xs = map f (filter p xs)
   ```
2. **Everything as `foldr` (and `foldl`):**
   ```haskell
   mapF :: (a -> b) -> [a] -> [b]
   mapF f = foldr (\x acc -> f x : acc) []

   filterF :: (a -> Bool) -> [a] -> [a]
   filterF p = foldr (\x acc -> if p x then x : acc else acc) []

   appendF :: [a] -> [a] -> [a]
   appendF xs ys = foldr (:) ys xs

   -- O(n^2) because (++) traverses acc at every step:
   reverseR :: [a] -> [a]
   reverseR = foldr (\x acc -> acc ++ [x]) []

   -- O(n) because (:) is O(1):
   reverseL :: [a] -> [a]
   reverseL = foldl (\acc x -> x : acc) []

   dec2int :: [Int] -> Int
   dec2int = foldl (\acc d -> acc * 10 + d) 0
   ```
3. **Unfold Pattern:**
   ```haskell
   unfold :: (b -> Bool) -> (b -> a) -> (b -> b) -> b -> [a]
   unfold p h t x
     | p x       = []
     | otherwise = h x : unfold p h t (t x)

   int2bin :: Int -> [Int]
   int2bin = unfold (== 0) (`mod` 2) (`div` 2)

   mapU :: (a -> b) -> [a] -> [b]
   mapU f = unfold null (f . head) tail
   ```
4. **Pipeline Practice (`altMap` & Luhn):**
   ```haskell
   altMap :: (a -> b) -> (a -> b) -> [a] -> [b]
   altMap _ _ []     = []
   altMap f g (x:xs) = f x : altMap g f xs

   luhnDouble :: Int -> Int
   luhnDouble n = let d = 2 * n in if d > 9 then d - 9 else d

   luhn :: [Int] -> Bool
   luhn xs = sum (altMap id luhnDouble (reverse xs)) `mod` 10 == 0
   ```

**Alternative Solutions (Direct Recursion, without `map`/`filter`/`foldr`/`foldl`/`unfold`/`altMap`/`reverse`/`sum`):**
```haskell
{-# LANGUAGE BangPatterns #-}

compToRec :: (a -> b) -> (a -> Bool) -> [a] -> [b]
compToRec _ _ [] = []
compToRec f p (x:xs)
  | p x       = f x : compToRec f p xs
  | otherwise = compToRec f p xs

mapRec :: (a -> b) -> [a] -> [b]
mapRec _ []     = []
mapRec f (x:xs) = f x : mapRec f xs

filterRec :: (a -> Bool) -> [a] -> [a]
filterRec _ [] = []
filterRec p (x:xs)
  | p x       = x : filterRec p xs
  | otherwise = filterRec p xs

appendRec :: [a] -> [a] -> [a]
appendRec []     ys = ys
appendRec (x:xs) ys = x : appendRec xs ys

reverseRec :: [a] -> [a]
reverseRec = go []
  where
    go acc []     = acc
    go acc (x:xs) = go (x:acc) xs

dec2intRec :: [Int] -> Int
dec2intRec = go 0
  where
    go !acc []     = acc
    go !acc (d:ds) = go (acc * 10 + d) ds

int2binRec :: Int -> [Int]
int2binRec 0 = []
int2binRec n = (n `mod` 2) : int2binRec (n `div` 2)

-- Single-pass Luhn without reverse/altMap/sum (returns sum and parity from the right):
luhnRec :: [Int] -> Bool
luhnRec xs = fst (go xs) `mod` 10 == 0
  where
    go []     = (0, False)
    go (d:ds) =
      let (s, dbl) = go ds
          v = if dbl then (let x = 2 * d in if x > 9 then x - 9 else x) else d
      in (s + v, not dbl)
```

</details>
