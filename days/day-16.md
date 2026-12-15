[← Day 15](day-15.md) | [Index](../README.md) | [Day 17 →](day-17.md)

# Day 16 — Checkpoint 2: Weeks 9–10 Graphs & Applicatives Drill

- **Phase:** 3 — Graphs & Applicatives
- **Syllabus:** Weeks 9–10 Integration (`Lectures 24–26`, Graph PDFs, preview of `Sample Question Paper.pdf` Q9–Q10)
- **Slides & PDFs:** [Haskell_Lecture_24.pdf](../slides/Week%209%20Lectures/Haskell_Lecture_24.pdf), [CYCLIC GRAPH PRACTICE EXAMPLE.pdf](../slides/Week%2010%20Lectures/CYCLIC%20GRAPH%20PRACTICE%20EXAMPLE.pdf), [Haskell_Lecture_25.pdf](../slides/Week%2010%20Lectures/Haskell_Lecture_25.pdf), [Haskell_Lecture_26.pdf](../slides/Week%2010%20Lectures/Haskell_Lecture_26.pdf), [Sample Question Paper.pdf](../slides/Sample%20Question%20Paper/Sample%20Question%20Paper.pdf) (Q9–Q10)
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) (§§5.4, 7.4, 11)
- **Target Time:** 90 minutes (60 min timed drill + 30 min review & error logging)

---

## 1. Reading Material

- Review [Day 13](day-13.md), [Day 14](day-14.md), and [Day 15](day-15.md).
- Skim [SYNTAX_AND_TECHNIQUES.md §5.4](../SYNTAX_AND_TECHNIQUES.md#54-applicative-controlapplicative-w10-l26) and [§7.4](../SYNTAX_AND_TECHNIQUES.md#74-three-graph-representations-w9-l24-w10-l25-cycex-index-inddecomp), then close notes for the timed drill.

---

## 2. How It Works — Comparing All 3 Graph Representations & `Applicative`

### Side-by-Side Comparison on One Graph Problem
Consider the **Sample Question Paper Q9–Q10** graph:
> Vertices `0..500`. From every **even** $N < 500$, draw a directed edge $N \to N + 1$. From every **odd** $N$, draw a directed edge $N \to N \text{ `div` } 5$. Decide `isReachable :: Int -> Int -> Bool`.

| Approach | How It Is Built | How Cycle Termination Works | Best Use Case |
|---|---|---|---|
| **1. Indexed (`Data.Graph` / `Data.Array`)** | `buildG (0, 500) edges` (or `array (0, 500) [...]`) | `Data.Graph.reachable` marks visited vertices internally | Static integer-indexed graphs; fast lookup; Sample Q9 |
| **2. Cyclic ("Tying the Knot")** | `nodes = [CNode n (nexts n) \| n <- [0..500]]` | Traversal **must** track a `visited :: [Int]` list of IDs | Pointer-like traversal without index lookups; Sample Q10 |
| **3. Inductive (FGL `Gr a b`)** | `embed` / `(&)` / `(:&)` from `empty` | `match v g` removes `v` and its incident edges from `g'` | Structural recursion (`gmap`, `dfsInd`, `ufold`) |

Notice the cycle at `0` and `1`:
`0` is even ($< 500$) $\to 1$; `1` is odd $\to 1 \text{ `div` } 5 = 0$! Without cycle protection (`visited` or `Data.Graph.reachable`), `isReachable 0 2` would loop between `0` and `1` forever!

### Core Lazy Streams & `Applicative` Patterns
- **`hamming` (Dijkstra's 2-3-5 stream):** `1 : merge (map (*2) hamming) (merge (map (*3) hamming) (map (*5) hamming))` — deduplicating equal heads (`x == y`) prevents duplicates like $6 = 2 \times 3 = 3 \times 2$.
- **`pascal`:** `iterate (\r -> zipWith (+) (0 : r) (r ++ [0])) [1]` shifts and adds each row to build the next.
- **`[]` vs `ZipList`:** `(+) <$> [1,2] <*> [10,20]` yields the **4-element** Cartesian product `[11,21,12,22]`; `getZipList $ (+) <$> ZipList [1,2] <*> ZipList [10,20]` yields the **2-element** pairwise sum `[11,22]`.

### Key Tricks & Pitfalls
- **Boundary condition `N = 500` in Q9–Q10:** `500` is even, **not** `< 500`, so `500` has **no outgoing edges**! Writing `if even n then n + 1` without `n < 500` creates an out-of-bounds edge `(500, 501)` that crashes `buildG (0, 500)` or `nodes !! 501`.
- **Self-loops & short cycles (`0 <-> 1`, `A -> B -> C -> A`):** In `reachable` (`Day17.hs`) and Q10's cyclic traversal, add `v` to `visited` as soon as it is popped/expanded, and skip neighbors already in `visited`.
- **`pure` for `ZipList`:** Remember `pure x = ZipList (repeat x)` (infinite) so `pure (+) <*> ZipList [1,2,3] <*> ZipList [10,20,30]` does not stop after 1 element.

---

## 3. Practice Questions

> **Starter File:** [Day17.hs](../practise/Day17.hs) | **Run Tests:** `./tests/run_day.sh 17` (**Partial** — plus Sample Q9–Q10 & `Applicative` drills below) | **Log Errors:** [ERROR_LOG.md](../ERROR_LOG.md)

0. **Predict Before Running:** Without opening GHCi, predict:
   - In the Sample Q9–Q10 `0..500` graph, what is the path from `25`, and is `isReachable 25 1` `True` or `False`? What about `isReachable 500 1`?
   - What is `take 10 hamming`?
   - What is `getZipList $ (,) <$> ZipList [1, 2, 3] <*> pure "ok"`?
   <details>
   <summary>Prediction Answers</summary>

   - `25` (odd) $\to 5$ (odd) $\to 1$ (odd) $\to 0$ (even) $\to 1 \dots$, so `isReachable 25 1` is `True`. `500` has no outgoing edges, so `isReachable 500 1` is `False`.
   - `[1, 2, 3, 4, 5, 6, 8, 9, 10, 12]`.
   - `[(1,"ok"), (2,"ok"), (3,"ok")]`.

   </details>

1. **Cycle-Safe Reachability & Lazy Streams (`Day17.hs`):** Implement `reachable :: Eq a => Graph a -> a -> [a]`, `hamming :: [Integer]`, and `pascal :: [[Integer]]`.
2. **Sample Paper Q9 Preview (`Data.Graph` `0..500`):** In a standalone file `Q9Q10Drill.hs`, build the `0..500` graph using `Data.Graph` (`buildG` and `reachable`) and define `isReachableQ9 :: Int -> Int -> Bool`.
3. **Sample Paper Q10 Preview (Cyclic `0..500`):** In the same file, build the exact same `0..500` graph using cyclic nodes (`data CNode = CNode Int [CNode]`) tied via lazy list indexing, implement cycle-safe `isReachableQ10 :: Int -> Int -> Bool`, and verify `isReachableQ9 s d == isReachableQ10 s d` across test pairs!
4. **`Applicative` Contrast (`Maybe` & `ZipList`):** Using `Control.Applicative`, write:
   - `pairwiseSum :: [Int] -> [Int] -> [Int]` using `ZipList`.
   - `validatePositive :: [Int] -> Maybe [Int]` using `traverse` (or `sequenceA` + helper `pos n = if n > 0 then Just n else Nothing`).
5. **Debug the Broken Code:** Find the two bugs in this Q9/Q10 attempt:
   ```haskell
   import Data.Graph (buildG, reachable)

   badEdges :: [(Int, Int)]
   badEdges = [(n, if even n then n + 1 else n `div` 5) | n <- [0..500]]

   badHamming :: [Integer]
   badHamming = 1 : merge (map (*2) badHamming) (map (*3) badHamming)
     where
       merge (x:xs) (y:ys) = if x <= y then x : merge xs (y:ys) else y : merge (x:xs) ys
       merge xs ys = xs ++ ys
   ```
- **Edge Cases to Test:** `isReachable 500 500` (`True`, trivial 0-step path) vs `isReachable 500 0` (`False`); `isReachable 0 2` (`False`, stuck in `0 <-> 1` cycle); `reachable` on a 3-node cycle; `validatePositive [1, 0, 3]` (`Nothing`).

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> :l practise/Day17.hs
> let g = [('A',['B']), ('B',['C']), ('C',['A']), ('D',['E']), ('E',[])]
> reachable g 'A'
"ABC"
> take 12 hamming
[1,2,3,4,5,6,8,9,10,12,15,16]
> take 5 pascal
[[1],[1,1],[1,2,1],[1,3,3,1],[1,4,6,4,1]]
```

</details>

<details>
<summary>Solutions</summary>

1. **`Day17.hs`:**
   ```haskell
   reachable :: Eq a => Graph a -> a -> [a]
   reachable g start = go [start] []
     where
       go [] visited = reverse visited
       go (v:vs) visited
         | v `elem` visited = go vs visited
         | otherwise =
             let nexts = maybe [] id (lookup v g)
             in go (nexts ++ vs) (v : visited)

   hamming :: [Integer]
   hamming = 1 : merge (map (*2) hamming) (merge (map (*3) hamming) (map (*5) hamming))
     where
       merge xs@(x:xt) ys@(y:yt)
         | x < y     = x : merge xt ys
         | y < x     = y : merge xs yt
         | otherwise = x : merge xt yt
       merge xs [] = xs
       merge [] ys = ys

   pascal :: [[Integer]]
   pascal = iterate nextRow [1]
     where
       nextRow row = zipWith (+) ([0] ++ row) (row ++ [0])
   ```
2. **Sample Q9 (`Data.Graph`):**
   ```haskell
   import Data.Graph (buildG, reachable)

   q9Edges :: [(Int, Int)]
   q9Edges =
     [ (n, if even n then n + 1 else n `div` 5)
     | n <- [0..500]
     , not (n == 500 && even n)
     ]

   isReachableQ9 :: Int -> Int -> Bool
   isReachableQ9 src dst = dst `elem` reachable (buildG (0, 500) q9Edges) src
   ```
3. **Sample Q10 (Cyclic Graph):**
   ```haskell
   data CNode = CNode Int [CNode]

   q10Nodes :: [CNode]
   q10Nodes = [CNode n (nexts n) | n <- [0..500]]
     where
       nexts n
         | even n && n < 500 = [q10Nodes !! (n + 1)]
         | odd n             = [q10Nodes !! (n `div` 5)]
         | otherwise         = []

   isReachableQ10 :: Int -> Int -> Bool
   isReachableQ10 src dst = go [q10Nodes !! src] []
     where
       go [] _ = False
       go (CNode n ns : qs) visited
         | n == dst         = True
         | n `elem` visited = go qs visited
         | otherwise        = go (ns ++ qs) (n : visited)
   ```
4. **`Applicative` Contrast:**
   ```haskell
   import Control.Applicative (ZipList(..), getZipList)

   pairwiseSum :: [Int] -> [Int] -> [Int]
   pairwiseSum xs ys = getZipList $ (+) <$> ZipList xs <*> ZipList ys

   validatePositive :: [Int] -> Maybe [Int]
   validatePositive = traverse (\n -> if n > 0 then Just n else Nothing)
   ```
5. **Debug Fixes:**
   - `badEdges` generates `(500, 501)`, which is outside the `(0, 500)` bounds of `buildG`! Filter `n < 500` for even nodes.
   - `badHamming` misses `*5` and does `if x <= y` without deduplicating `x == y`, so `6`, `12`, `18`, ... appear multiple times. Add an explicit `x == y` branch `x : merge xt yt`.

</details>
