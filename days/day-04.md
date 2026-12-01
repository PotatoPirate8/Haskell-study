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

---

## 3. Practice Questions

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
