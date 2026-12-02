[← Previous: Day 14](day-14.md) | [Index](../README.md) | [Next: Day 16 →](day-16.md)

# Day 15 — Evaluation Strategies (CBV/CBN) & Laziness

- **Phase:** 3 — Graphs, Proofs, Laziness & Lambda Calculus
- **Syllabus:** Week 7 (Lectures 19–21, Lab 13–14)
- **Topics:** Evaluation Strategies, Call by Value and Call by Name, Laziness
- **Target Time:** 1.5–2 hours

---

## 1. Reading Material

- **Course Notes:** Week 7 Lectures 19–21 (Evaluation Strategies, Call by Value and Call by Name, Laziness) & Lab 13–14.
- **Supplementary Reading (Optional):**
  - *Programming in Haskell* (Hutton): Ch. 15 (Lazy Evaluation).

---

## 2. How It Works

### Redexes & Evaluation Orders
A **redex** (reducible expression) is a function application that can be simplified via substitution. Given:
```haskell
square x = x * x
```
Compare how `square (1 + 2)` evaluates under each strategy:

1. **Call by Value (CBV / Innermost / Strict / Applicative Order):**
   Evaluate arguments *before* substituting into the function body:
   `square (1 + 2)` $\rightarrow$ `square 3` $\rightarrow$ `3 * 3` $\rightarrow$ `9`.
   - **Pro:** Argument evaluated only once.
   - **Con:** Diverges if an *unused* argument diverges (e.g., `fst (1, loop)` loops forever!).

2. **Call by Name (CBN / Outermost / Normal Order):**
   Substitute arguments *unevaluated* into the function body first:
   `square (1 + 2)` $\rightarrow$ `(1 + 2) * (1 + 2)` $\rightarrow$ `3 * (1 + 2)` $\rightarrow$ `3 * 3` $\rightarrow$ `9`.
   - **Pro:** Terminates whenever *any* reduction order can terminate (`fst (1, loop)` $\rightarrow$ `1`).
   - **Con:** Duplicated arguments (`x * x`) get evaluated multiple times!

3. **Call by Need (Lazy Evaluation — Haskell's strategy):**
   **CBN + Sharing:** The argument `(1 + 2)` is shared via a pointer/thunk. The first time it's demanded, `(1 + 2)` reduces to `3` and overwrites the thunk—so the second use sees `3` immediately!

### Laziness in Practice: Infinite Structures & Modularity
- Infinite lists are **potential** values generated on demand:
  ```haskell
  ones :: [Int]
  ones = 1 : ones

  fibs :: [Integer]
  fibs = 0 : 1 : zipWith (+) fibs (tail fibs)

  primes :: [Int]
  primes = sieve [2..]
    where sieve (p:xs) = p : sieve [x | x <- xs, x `mod` p /= 0]
  ```
- **GHCi `:sprint`:** Inspects an expression *without* forcing evaluation (`_` indicates an unevaluated thunk). Note: polymorphic bindings (like `let xs = [1..5]`) may evaluate weirdly due to typeclass defaulting—give concrete types (`let xs = [1..5] :: [Int]`) when testing `:sprint`!

### Common Pitfalls
- **Space leaks with `foldl`:** `foldl (+) 0 [1..1000000]` builds a chain of 1,000,000 thunks before reducing. Use `Data.List.foldl'` when strict accumulation is needed.
- **WHNF (Weak Head Normal Form):** Haskell evaluates only to the outermost constructor or lambda (`x : _`), not deep inside fields unless demanded.

### Key Tricks for Today's Practice
- **Tracing CBV vs. CBN vs. Call-by-Need:**
  - **CBV** evaluates every argument completely *before* substituting—if any argument diverges (`inf`), the whole call diverges even if the parameter is unused.
  - **CBN** substitutes the raw expression text wherever the parameter appears, duplicating arithmetic (`(2 * 3) + (2 * 3)` = 2 multiplications!).
  - **Call-by-Need** substitutes a *shared pointer* to `(2 * 3)`, evaluating it once (`6`) when first demanded and reusing `6` thereafter.
- **Reading `:sprint` output:** `_` means an unevaluated thunk. `seq (head xs) ()` forces the outer list structure to WHNF (`(:)`), *and* forces the first element (`head xs`), leaving the rest of the tail as `_`.
- **Stopping an infinite `iterate'` stream:** Pattern-match consecutive pairs `(a:b:rest)` in a helper `within eps` and return `b` once `abs (a - b) < eps`.
- **Infinite trees & `cutTree`:** Build `infTree` corecursively (no base case!) and guard `cutTree` with `n <= 0 = Empty` so evaluation stops at depth `n`.

---

## 3. Practice Questions

> **Starter File:** [Day15.hs](../practise/Day15.hs) | **Run Tests:** `./tests/run_day.sh 15`

0. **Predict Before Running:**
   - What does `:sprint xs` print right after `let xs = map (*2) [1..5] :: [Int]`?
   - Why does `take 0 infTree` / `cutTree 0 infTree` terminate even though `infTree` has no base case?
   <details>
   <summary>Prediction Answers</summary>

   - `xs = _` (completely unevaluated thunk).
   - `cutTree 0 _` matches `n <= 0` *before* inspecting `infTree`, so `infTree` is never forced.

   </details>

1. **Reduction Traces:** Given `mult (x, y) = x * y` and `inf = 1 + inf`, trace step-by-step:
   - `fst (1 + 2, inf)` under CBV vs CBN.
   - `(\x -> x + x) (2 * 3)` under CBV, CBN, and Call by Need (counting total multiplications/additions in each!).
2. **GHCi `:sprint` Lab:** In GHCi, run:
   ```ghci
   let xs = map (*2) [1..5] :: [Int]
   :sprint xs
   seq (head xs) ()
   :sprint xs
   take 3 xs
   :sprint xs
   ```
   Observe what changes from `_` to concrete values at each step.
3. **Infinite Data Coding:**
   - Implement `iterate' :: (a -> a) -> a -> [a]`.
   - Implement Newton's square root approximation `sqroot :: Double -> Double` using an infinite sequence of approximations `next a = (a + n/a) / 2` and stopping when `abs (a - b) < 1e-9`.
   - Define an infinite binary tree `infTree :: Tree (Int, Int)` where root is `(0,0)` and node `(l, r)` has children `(l+1, r)` and `(l, r+1)`, plus `cutTree :: Int -> Tree a -> Tree a` to take the top `n` levels.
4. **Debug the Broken Code:** Why does `cutBad` loop forever when given `infTree`?
   ```haskell
   cutBad _ Empty        = Empty
   cutBad 0 _            = Empty
   cutBad n (Node x l r) = Node x (cutBad (n - 1) l) (cutBad (n - 1) r)
   ```
   <details>
   <summary>Debug Fix</summary>

   - Pattern-matching `Empty` **first** forces `infTree` to WHNF even when `n == 0` (and negative `n` would also miss `0`). Always check `n <= 0` **first** (`cutTree n _ | n <= 0 = Empty`)!

   </details>

- **Edge Cases to Test:** `cutTree 0 infTree == Empty`, `cutTree (-1) infTree == Empty`, and `sqroot` on perfect squares (`9.0`) vs non-squares (`2.0`).

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> take 10 fibs
[0,1,1,2,3,5,8,13,21,34]
> take 8 primes
[2,3,5,7,11,13,17,19]
> sqroot 2
1.414213562373095
```

</details>

<details>
<summary>Solutions</summary>

1. **Reduction Traces:**
   - **`fst (1 + 2, inf)`:**
     - *CBV:* Must evaluate `(1 + 2, inf)` first $\rightarrow$ evaluates `1 + 2` to `3` $\rightarrow$ evaluates `inf` $\rightarrow$ `1 + inf` $\rightarrow$ `1 + (1 + inf)` $\rightarrow$ **diverges (loops forever)**.
     - *CBN:* `fst (1 + 2, inf)` $\rightarrow$ `1 + 2` $\rightarrow$ `3` (terminates; `inf` is never demanded!).
   - **`(\x -> x + x) (2 * 3)`:**
     - *CBV:* `(\x -> x + x) (2 * 3)` $\rightarrow$ `(\x -> x + x) 6` $\rightarrow$ `6 + 6` $\rightarrow$ `12` (**1 mult, 1 add**).
     - *CBN:* `(\x -> x + x) (2 * 3)` $\rightarrow$ `(2 * 3) + (2 * 3)` $\rightarrow$ `6 + (2 * 3)` $\rightarrow$ `6 + 6` $\rightarrow$ `12` (**2 mults, 1 add**).
     - *Call by Need:* `(\x -> x + x) t` (where `t = 2 * 3`) $\rightarrow$ `t + t` $\rightarrow$ demands left `t`, reduces `2 * 3` once to `6` and updates `t := 6` $\rightarrow$ `6 + 6` $\rightarrow$ `12` (**1 mult, 1 add**).
2. **GHCi `:sprint` Lab:**
   - After `let xs = map (*2) [1..5] :: [Int]`: `:sprint xs` prints `xs = _` (wholly unevaluated).
   - After `seq (head xs) ()`: `xs` is forced to WHNF (`(:)`) and `head xs` is forced to `2`, so `:sprint xs` prints `xs = 2 : _`!
   - After `take 3 xs` (printed in GHCi): elements 1–3 are demanded, so `:sprint xs` prints `xs = 2 : 4 : 6 : _` (elements 4 and 5 remain unevaluated inside `_`).
3. **Infinite Data Coding:**
   ```haskell
   iterate' :: (a -> a) -> a -> [a]
   iterate' f x = x : iterate' f (f x)

   sqroot :: Double -> Double
   sqroot n = within 1e-9 (iterate' (\a -> (a + n / a) / 2) 1.0)
     where
       within eps (a:b:rest)
         | abs (a - b) < eps = b
         | otherwise         = within eps (b : rest)
       within _ _ = error "unreachable"

   data Tree a = Empty | Node a (Tree a) (Tree a) deriving (Show, Eq)

   infTree :: Tree (Int, Int)
   infTree = go (0, 0)
     where go (l, r) = Node (l, r) (go (l + 1, r)) (go (l, r + 1))

   cutTree :: Int -> Tree a -> Tree a
   cutTree n _ | n <= 0 = Empty
   cutTree _ Empty      = Empty
   cutTree n (Node x l r) = Node x (cutTree (n - 1) l) (cutTree (n - 1) r)
   ```

**Alternative Solution (`sqroot` via Direct Tail Recursion, without `iterate'`):**
```haskell
sqrootRec :: Double -> Double
sqrootRec n = go 1.0
  where
    go a =
      let b = (a + n / a) / 2
      in if abs (a - b) < 1e-9 then b else go b
```

</details>
