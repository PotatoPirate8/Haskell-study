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

---

## 3. Practice Questions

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
