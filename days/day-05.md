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

---

## 3. Practice Questions

1. **Comprehension to HOF:** Rewrite `[f x | x <- xs, p x]` using only `map` and `filter`.
2. **Everything as `foldr`:** Implement these using `foldr` (no explicit recursion):
   - `mapF :: (a -> b) -> [a] -> [b]`
   - `filterF :: (a -> Bool) -> [a] -> [a]`
   - `appendF :: [a] -> [a] -> [a]`
   - `reverseR :: [a] -> [a]` and `reverseL :: [a] -> [a]` (using `foldl`) — compare their time complexities!
   - `dec2int :: [Int] -> Int` converting `[2, 3, 4, 5]` to `2345` using `foldl`.
3. **Unfold Pattern:** Write `unfold :: (b -> Bool) -> (b -> a) -> (b -> b) -> b -> [a]` (stops when predicate is `True`, produces head with `h`, updates seed with `t`), then use `unfold` to implement `int2bin` and `mapU`.
4. **Pipeline Practice:** Write `altMap :: (a -> b) -> (a -> b) -> [a] -> [b]` that alternates applying two functions across a list (`altMap (+10) (+100) [0,1,2,3,4] == [10,101,12,103,14]`), then use it to implement Luhn's card check algorithm.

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
