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

---

## 3. Practice Questions (60-Minute Timed Set)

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
