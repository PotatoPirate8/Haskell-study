[← Previous: Day 03](day-03.md) | [Index](../README.md) | [Next: Day 05 →](day-05.md)

# Day 04 — Recursion & Tail Recursion

- **Phase:** 1 — Core Foundations & Fluency
- **Syllabus:** Week 3 (Lectures 7–9, Lab 5–6)
- **Topics:** Recursion in Haskell, Tail Recursion
- **Target Time:** 1.5–2 hours

---

## 1. Reading Material

- **Course Notes:** Week 3 Lectures 7–9 (Recursion in Haskell, Tail Recursion) & Lab 5–6.
- **Supplementary Reading (Optional):**
  - *Programming in Haskell* (Hutton): Ch. 6 (Recursive Functions).
  - *Learn You a Haskell*: Ch. 4 (*Hello Recursion!*).

---

## 2. How It Works

### Structural Recursion Recipe
To define a recursive function on lists or numbers:
1. **Determine the type** (e.g., `myLength :: [a] -> Int`).
2. **Enumerate the cases** (e.g., `[]` and `(x:xs)`, or `0` and `n`).
3. **Define base case(s)** (simplest input that terminates immediately).
4. **Define recursive step** (assume the function works on smaller subparts like `xs` or `n - 1`).
5. **Generalize and simplify** (check constraints and edge cases like negative `n`).

```haskell
-- Standard structural recursion on lists
insert :: Ord a => a -> [a] -> [a]
insert x [] = [x]
insert x (y:ys)
  | x <= y    = x : y : ys
  | otherwise = y : insert x ys

isort :: Ord a => [a] -> [a]
isort []     = []
isort (x:xs) = insert x (isort xs)
```

### Tail Recursion & Accumulators
A function is **tail-recursive** if the recursive call is the **outermost** operation (nothing left to compute after the recursive call returns).
- **Non-tail-recursive:** `sum (x:xs) = x + sum xs` — must wait for `sum xs` to return before doing `x + ...`.
- **Tail-recursive (with accumulator):**
  ```haskell
  sumTR :: [Int] -> Int
  sumTR xs = go 0 xs
    where
      go acc []     = acc
      go acc (y:ys) = go (acc + y) ys
  ```
- **Laziness caveat in Haskell:** Because Haskell is lazy, `acc + y` builds an unevaluated thunk `(((0 + 1) + 2) + 3)...` unless forced! When performance matters, force the accumulator with `seq` or `BangPatterns` (`!acc`):
  ```haskell
  go !acc (y:ys) = go (acc + y) ys
  ```
- **When NOT to use tail recursion:** When building a list lazily from the front (`map f (x:xs) = f x : map f xs`), **guarded recursion** (constructor `:` on the outside) allows consumers like `take 5` to work in $O(1)$ space even on infinite lists. Reversing an accumulator would break infinite lists!

### Common Pitfalls
- **Infinite recursion on negative inputs:** `fact n = n * fact (n - 1)` diverges for `n < 0` unless guarded (`n <= 0`).
- **Quadratic `++` in `reverse`:** `reverse (x:xs) = reverse xs ++ [x]` is $O(n^2)$. The tail-recursive accumulator version `go acc (x:xs) = go (x:acc) xs` is $O(n)$.

### Key Tricks for Today's Practice
- **Guard numeric countdowns:** In `myReplicate`, `myIndex`, and `factTR`, check `n <= 0` (or `n < 0`) so negative numbers cannot trigger infinite recursion.
- **Two base cases for `msort`:** Both `msort [] = []` and `msort [x] = [x]` are mandatory—splitting a 1-element list with `halve` produces `([], [x])`, which would recurse forever without `[x]`.
- **Two-accumulator Fibonacci (`fibTR`):** Instead of calling `fib (n-1) + fib (n-2)`, carry `(a, b) = (fib i, fib (i+1))` and step with `go b (a + b) (k - 1)` for $O(n)$ time.
- **`maxListTR` base value:** Start the accumulator at the first element `x` (`go x xs`) and return `Maybe a` (`Nothing` on `[]`) instead of assuming a dummy minimum value.
- **Mutual recursion:** `myEven 0 = True` / `myEven n = myOdd (n - 1)` paired with `myOdd 0 = False` / `myOdd n = myEven (n - 1)`.

---

## 3. Practice Questions

> **Starter File:** [Day04.hs](../practise/Day04.hs) | **Run Tests:** `./tests/run_day.sh 04`

0. **Predict Before Running:**
   - What happens if `msort` omits the `[x]` base case (`msort [] = []` only)?
   - Which returns in $O(1)$ space on `[1..]` (infinite): `take 3 (map (+1) [1..])` or `reverseTR [1..]`?
   <details>
   <summary>Prediction Answers</summary>

   - Infinite recursion: `halve [x]` yields `([], [x])`, so `msort [x]` keeps calling `msort [x]`.
   - `take 3 (map (+1) [1..])` uses guarded recursion (`:`) and finishes immediately; `reverseTR [1..]` never terminates because it must reach `[]`.

   </details>

1. **Standard List Recursion:** Implement from scratch (without Prelude versions):
   - `myAnd :: [Bool] -> Bool`
   - `myConcat :: [[a]] -> [a]`
   - `myReplicate :: Int -> a -> [a]`
   - `myIndex :: [a] -> Int -> a` (equivalent to `(!!)`)
   - `myElem :: Eq a => a -> [a] -> Bool`
2. **Merge Sort:**
   - Implement `merge :: Ord a => [a] -> [a] -> [a]` merging two sorted lists.
   - Implement `msort :: Ord a => [a] -> [a]` using `halve` (from Day 02) and `merge`.
3. **Tail Recursion Conversions:** Write tail-recursive (`go acc ...`) versions of:
   - `factTR :: Integer -> Integer`
   - `reverseTR :: [a] -> [a]`
   - `fibTR :: Int -> Integer` (use *two* accumulators `(a, b)` for $O(n)$ Fibonacci!)
   - `maxListTR :: Ord a => [a] -> Maybe a`
4. **Mutual Recursion:** Write `myEven :: Int -> Bool` and `myOdd :: Int -> Bool` using mutual recursion for non-negative integers.
5. **Debug the Broken Code:** Spot the two termination/performance bugs:
   ```haskell
   repBad 0 _ = []
   repBad n x = x : repBad (n - 1) x

   maxBad [x]    = x
   maxBad (x:xs) = max x (maxBad xs)
   ```
   <details>
   <summary>Debug Fix</summary>

   - `repBad (-1) 'a'` loops forever; guard `| n <= 0 = []`.
   - `maxBad []` crashes with non-exhaustive pattern; return `Maybe a` (`Nothing` on `[]`).

   </details>

- **Edge Cases to Test:** Negative counts in `myReplicate (-2) 'a'`, empty lists in `myAnd []`, `msort []`, `maxListTR []`, and `factTR 0 == 1`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> msort [5,2,9,1,5,6]
[1,2,5,5,6,9]
> fibTR 50
12586269025
> reverseTR "haskell"
"lleksah"
> maxListTR ([] :: [Int])
Nothing
```

</details>

<details>
<summary>Solutions</summary>

1. **Standard List Recursion:**
   ```haskell
   myAnd :: [Bool] -> Bool
   myAnd []     = True
   myAnd (b:bs) = b && myAnd bs

   myConcat :: [[a]] -> [a]
   myConcat []       = []
   myConcat (xs:xss) = xs ++ myConcat xss

   myReplicate :: Int -> a -> [a]
   myReplicate n x
     | n <= 0    = []
     | otherwise = x : myReplicate (n - 1) x

   myIndex :: [a] -> Int -> a
   myIndex [] _     = error "myIndex: index out of bounds"
   myIndex (x:_) 0  = x
   myIndex (_:xs) n
     | n < 0     = error "myIndex: negative index"
     | otherwise = myIndex xs (n - 1)

   myElem :: Eq a => a -> [a] -> Bool
   myElem _ [] = False
   myElem y (x:xs)
     | y == x    = True
     | otherwise = myElem y xs
   ```
2. **Merge Sort:**
   ```haskell
   halve :: [a] -> ([a], [a])
   halve xs = splitAt (length xs `div` 2) xs

   merge :: Ord a => [a] -> [a] -> [a]
   merge [] ys = ys
   merge xs [] = xs
   merge (x:xs) (y:ys)
     | x <= y    = x : merge xs (y:ys)
     | otherwise = y : merge (x:xs) ys

   msort :: Ord a => [a] -> [a]
   msort []  = []
   msort [x] = [x]
   msort xs  = merge (msort ls) (msort rs)
     where (ls, rs) = halve xs
   ```
3. **Tail Recursion Conversions:**
   ```haskell
   {-# LANGUAGE BangPatterns #-}

   factTR :: Integer -> Integer
   factTR n = go 1 n
     where
       go !acc k
         | k <= 1    = acc
         | otherwise = go (acc * k) (k - 1)

   reverseTR :: [a] -> [a]
   reverseTR = go []
     where
       go acc []     = acc
       go acc (x:xs) = go (x : acc) xs

   fibTR :: Int -> Integer
   fibTR n = go 0 1 n
     where
       go !a _ 0  = a
       go !a !b k = go b (a + b) (k - 1)

   maxListTR :: Ord a => [a] -> Maybe a
   maxListTR []     = Nothing
   maxListTR (x:xs) = Just (go x xs)
     where
       go m []     = m
       go m (y:ys) = go (max m y) ys
   ```
4. **Mutual Recursion:**
   ```haskell
   myEven :: Int -> Bool
   myEven 0 = True
   myEven n = myOdd (n - 1)

   myOdd :: Int -> Bool
   myOdd 0 = False
   myOdd n = myEven (n - 1)
   ```

**Alternative Solution (`msort` splitting without `length` or `splitAt`):**
```haskell
splitAlt :: [a] -> ([a], [a])
splitAlt []       = ([], [])
splitAlt [x]      = ([x], [])
splitAlt (x:y:xs) = let (ls, rs) = splitAlt xs in (x:ls, y:rs)

msortAlt :: Ord a => [a] -> [a]
msortAlt []  = []
msortAlt [x] = [x]
msortAlt xs  = merge (msortAlt ls) (msortAlt rs)
  where (ls, rs) = splitAlt xs
```

</details>
