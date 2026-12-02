[← Previous: Day 16](day-16.md) | [Index](../README.md) | [Next: Day 18 →](day-18.md)

# Day 17 — Checkpoint 2: Assessment 2 Timed Drill (Weeks 6–7)

- **Phase:** 3 — Graphs, Proofs, Laziness & Lambda Calculus
- **Syllabus:** Review of Weeks 6–7 (Assessment 2 scope)
- **Target Time:** 90 minutes (60 min timed drill + 30 min review)

---

## 1. Reading Material

- Review [Day 12](day-12.md) through [Day 16](day-16.md) and Lab 11–14.

---

## 2. How It Works — Checkpoint Protocol

Assessment 2 combines **coding (graphs + lazy streams)** with **formal reasoning (induction + reduction traces + lambda calculus)**:
1. Spend 30 minutes on the **Haskell Coding** tasks in `Checkpoint2.hs` using GHC/GHCi.
2. Spend 30 minutes on **Written Proofs & Reductions** (no computer assistance for the proof/reduction steps!).
3. Spend 30 minutes checking every answer and cleaning up weak areas before Phase 4.

### Key Tricks for Today's Practice
- **`reachable` in 8 lines:** Reuse BFS/DFS with `visited`; using a queue (`vs ++ neighbors v`) and returning `reverse visited` gives vertices in discovery order and ignores disconnected nodes/cycles automatically.
- **Duplicate-free `hamming`:** A standard `merge` keeps duplicates (`2 * 3 == 3 * 2 == 6`). Make `mergeU` emit `x` **once** and advance *both* tails when `x == y`!
- **`pascal` via `zipWith (+)`:** Each row after `[1]` is `zipWith (+) (0 : row) (row ++ [0])`—feed that directly into `iterate` starting at `[1]`.
- **Structural induction on `sum (flatten t)`:** State IH for **both** `l` and `r`, expand `flatten (Node x l r)`, apply the `sum (xs ++ ys)` lemma twice, then substitute both IHs.
- **Lambda calculus capture check:** In `(λx. λy. y x) (y w)`, notice `y` is free in `(y w)`, so $\alpha$-rename `λy` to `λz` *before* $\beta$-reducing.

---

## 3. Practice Questions (60-Minute Timed Set)

> **Starter File (Part A):** [Day17.hs](../practise/Day17.hs) | **Run Tests:** `./tests/run_day.sh 17` | **Log Score:** [ERROR_LOG.md](../ERROR_LOG.md)
>
> **Suggested Scoring Rubric (100 Marks):** Part A #1 (25) + Part A #2 (25) + Part B #3 (20) + Part B #4 (15) + Part B #5 (15).

### Part A — Coding (30 mins)
1. **Cyclic Graph Reachability (15 mins):** Given `type Graph a = [(a, [a])]`, write `reachable :: Eq a => Graph a -> a -> [a]` returning all distinct vertices reachable from `start` (must terminate on cycles and disconnected graphs).
2. **Lazy Infinite Streams (15 mins):**
   - Define `hamming :: [Integer]` (ordered list of numbers of the form $2^i 3^j 5^k$: `1, 2, 3, 4, 5, 6, 8, 9, 10, 12...`) using a lazy `merge` without duplicates.
   - Or define `pascal :: [[Integer]]` (infinite Pascal's triangle) using `zipWith (+)`.

### Part B — Proofs & Reductions (30 mins)
3. **Structural Induction (12 mins):** Given:
   ```haskell
   sumTree Empty        = 0
   sumTree (Node x l r) = x + sumTree l + sumTree r
   flatten Empty        = []
   flatten (Node x l r) = flatten l ++ [x] ++ flatten r
   ```
   Prove `sum (flatten t) == sumTree t` for all finite `Tree Int` (use `sum (xs ++ ys) == sum xs + sum ys` as a helper lemma).
4. **CBV vs CBN (8 mins):** Trace `(\x -> \y -> x) (2 + 3) (head [])` under both Call by Value and Call by Name. Which terminates and why?
5. **Lambda Calculus (10 mins):**
   - Compute $FV((\lambda x.\, \lambda y.\, x\, z)\, (x\, y))$.
   - Reduce $(\lambda x.\, \lambda y.\, y\, x)\, (y\, w)$ to normal form without variable capture.

- **Edge Cases to Test:** Cycles + disconnected components in `reachable`, deduplicating `2*3 == 3*2 == 6` in `hamming`, and `Empty` base case in `sum (flatten t) == sumTree t`.

<details>
<summary>GHCi Verification Checks (Part A) & Key Checks (Part B)</summary>

```ghci
> take 12 hamming
[1,2,3,4,5,6,8,9,10,12,15,16]
> take 5 pascal
[[1],[1,1],[1,2,1],[1,3,3,1],[1,4,6,4,1]]
```
- **Part B #4:** CBV diverges/crashes on `head []`; CBN returns `\y -> 5` (or `\y -> 2 + 3` if unreduced inside lambda).
- **Part B #5:** $FV = \{z, x, y\}$; reduction $\to_\beta \lambda z.\, z\, (y\, w)$.

</details>

<details>
<summary>Solutions</summary>

### Part A — Coding
1. **Cyclic Graph Reachability:**
   ```haskell
   type Graph a = [(a, [a])]

   reachable :: Eq a => Graph a -> a -> [a]
   reachable g start = reverse (go [] [start])
     where
       neighbors v = maybe [] id (lookup v g)
       go visited [] = visited
       go visited (v:vs)
         | v `elem` visited = go visited vs
         | otherwise        = go (v : visited) (vs ++ neighbors v)
   ```
2. **Lazy Infinite Streams:**
   ```haskell
   mergeU :: Ord a => [a] -> [a] -> [a]
   mergeU [] ys = ys
   mergeU xs [] = xs
   mergeU (x:xs) (y:ys)
     | x < y     = x : mergeU xs (y:ys)
     | x > y     = y : mergeU (x:xs) ys
     | otherwise = x : mergeU xs ys

   hamming :: [Integer]
   hamming = 1 : mergeU (map (*2) hamming) (mergeU (map (*3) hamming) (map (*5) hamming))

   pascal :: [[Integer]]
   pascal = iterate (\row -> zipWith (+) (0 : row) (row ++ [0])) [1]
   ```

### Part B — Proofs & Reductions
3. **Structural Induction (`sum (flatten t) == sumTree t`):**
   - **Base case (`t = Empty`):**
     - LHS: `sum (flatten Empty) = sum [] = 0`
     - RHS: `sumTree Empty = 0` ✓
   - **Inductive case (`t = Node x l r`):** Assume IHs `sum (flatten l) == sumTree l` and `sum (flatten r) == sumTree r`.
     ```text
       sum (flatten (Node x l r))
     =   { def of flatten }
       sum (flatten l ++ ([x] ++ flatten r))
     =   { lemma: sum (as ++ bs) == sum as + sum bs }
       sum (flatten l) + sum ([x] ++ flatten r)
     =   { lemma again, and sum [x] == x }
       sum (flatten l) + x + sum (flatten r)
     =   { IHs }
       sumTree l + x + sumTree r
     =   { commutativity/associativity of (+) }
       x + sumTree l + sumTree r
     =   { def of sumTree }
       sumTree (Node x l r)
     ```
     ✓

4. **CBV vs CBN on `(\x -> \y -> x) (2 + 3) (head [])`:**
   - **CBV:** Evaluates `(2 + 3)` to `5`, passes to `\x -> \y -> x` yielding `(\y -> 5) (head [])`, then must evaluate argument `head []` before applying `\y -> 5` $\rightarrow$ **crashes/diverges (`Exception: Prelude.head: empty list`)**.
   - **CBN:** `(\x -> \y -> x) (2 + 3) (head [])` $\to_\beta$ `(\y -> 2 + 3) (head [])` $\to_\beta$ `2 + 3` $\to$ `5` (terminates because `(head [])` is unused and never forced!).

5. **Lambda Calculus:**
   - $FV((\lambda x.\, \lambda y.\, x\, z)\, (x\, y)) = FV(\lambda x.\, \lambda y.\, x\, z) \cup FV(x\, y) = \{z\} \cup \{x, y\} = \{x, y, z\}$.
   - $(\lambda x.\, \lambda y.\, y\, x)\, (y\, w) \equiv_\alpha (\lambda x.\, \lambda z.\, z\, x)\, (y\, w) \to_\beta \lambda z.\, z\, (y\, w)$.

**Alternative Solution (`pascal` via Direct Recursion, without `iterate`/`zipWith`):**
```haskell
pascalRec :: [[Integer]]
pascalRec = build [1]
  where
    build row = row : build (nextRow (0 : row))
    nextRow [x]      = [x]
    nextRow (x:y:xs) = (x + y) : nextRow (y:xs)
    nextRow []       = []
```

</details>
