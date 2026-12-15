[← Day 24](day-24.md) | [Index](../README.md) | [Day 26 →](day-26.md)

# Day 25 — Sample Question Paper Part II (Q7–Q10: `altMap`, `balanced`, `Data.Graph` & Cyclic `0..500`)

- **Phase:** 5 — Sample Paper Walkthroughs, Timed Mocks & Exam Polishing
- **Syllabus:** `Sample Question Paper.pdf` (Questions 7–10) & Week 9 Graph Approaches
- **Slides & PDFs:** [Sample Question Paper.pdf](../slides/Sample%20Question%20Paper/Sample%20Question%20Paper.pdf), [Haskell_Lecture_24.pdf](../slides/Week%209%20Lectures/Haskell_Lecture_24.pdf), [CYCLIC GRAPH PRACTICE EXAMPLE.pdf](../slides/Week%2010%20Lectures/CYCLIC%20GRAPH%20PRACTICE%20EXAMPLE.pdf)
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) (§§7.4, 11)
- **Target Time:** 1.5–2 hours (20 minutes per question + Q9/Q10 verification)

---

## 1. Reading Material

- **Exam Paper:** [Sample Question Paper.pdf](../slides/Sample%20Question%20Paper/Sample%20Question%20Paper.pdf) — read **Questions 7–10** (Pages 3–4).
- **Course Slides:** [Haskell_Lecture_24.pdf](../slides/Week%209%20Lectures/Haskell_Lecture_24.pdf) (Indexed `Data.Graph` & Cyclic Graphs / Tying the Knot).

---

## 2. How It Works

### Q7 — `altMap :: (a -> b) -> (a -> b) -> [a] -> [b]` `[10]`
Applies `f` and `g` alternately to elements of a list (`f` on index 0, `g` on index 1, `f` on index 2, ...):
```haskell
altMap :: (a -> b) -> (a -> b) -> [a] -> [b]
altMap _ _ []     = []
altMap f g (x:xs) = f x : altMap g f xs
```
Notice the elegant **argument swap** `altMap g f xs` in the recursive call—no index counter needed!

### Q8 — `balanced :: Tree a -> Bool` `[10]`
Given `data Tree a = Leaf a | Node (Tree a) (Tree a)`:
- A `Leaf` is trivially balanced (`1` leaf).
- A `Node l r` is balanced iff:
  1. `abs (leaves l - leaves r) <= 1`, **AND**
  2. `balanced l && balanced r` (every subtree must also be balanced!).

### Q9 vs. Q10 — The `0..500` Graph Problem (20% of the Sample Paper!)
Both Q9 and Q10 define the **exact same directed graph** on vertices `0..500`:
- For every **even** `n` with `n < 500`: directed edge `n -> n + 1` (note: `500` is NOT `< 500`, so `500` has **no** outgoing edges!).
- For every **odd** `n` (`1, 3, ..., 499`): directed edge `n -> n \`div\` 5`.

Notice immediately that this graph **has cycles**! For example:
`0 -> 1 -> 0 -> 1 -> ...` (`0` is even $< 500$ $\to 1$; `1` is odd $\to 1 \text{ `div` } 5 = 0$).
Similarly, `4 -> 5 -> 1 -> 0 -> 1 ...`, and `10 -> 11 -> 2 -> 3 -> 0 -> 1 ...`.

#### Q9: Indexed Approach (`Data.Graph`)
```haskell
import Data.Graph (Graph, buildG, reachable)

edges0500 :: [(Int, Int)]
edges0500 =
  [(n, n + 1)     | n <- [0, 2 .. 498]] ++
  [(n, n `div` 5) | n <- [1, 3 .. 499]]

graphQ9 :: Graph
graphQ9 = buildG (0, 500) edges0500

isReachableQ9 :: Int -> Int -> Bool
isReachableQ9 u v
  | u < 0 || u > 500 || v < 0 || v > 500 = False
  | otherwise = v `elem` reachable graphQ9 u
```
`Data.Graph.reachable` handles cycles internally and returns all vertices reachable from `u`.

#### Q10: Cyclic Dependency Approach ("Tying the Knot")
Build an immutable cyclic node list `nodesQ10 :: [CNode]` where each node's neighbor list references `nodesQ10 !! target` lazily:
```haskell
data CNode = CNode Int [CNode]

nodesQ10 :: [CNode]
nodesQ10 = [CNode n (nexts n) | n <- [0..500]]
  where
    nexts n
      | even n && n < 500 = [nodesQ10 !! (n + 1)]
      | odd n             = [nodesQ10 !! (n `div` 5)]
      | otherwise         = []

isReachableQ10 :: Int -> Int -> Bool
isReachableQ10 u v
  | u < 0 || u > 500 || v < 0 || v > 500 = False
  | otherwise = search [nodesQ10 !! u] []
  where
    search [] _ = False
    search (CNode nid nbrs : queue) visited
      | nid == v           = True
      | nid `elem` visited = search queue visited
      | otherwise          = search (nbrs ++ queue) (nid : visited)
```

### Key Tricks for Today's Practice
- **Don't forget `&& balanced l && balanced r` in Q8:** Checking only the root's leaf difference fails when a top-level tree has `(3, 2)` leaves overall, yet its left subtree is `(3, 0)` (unbalanced!).
- **Respect `n < 500` in Q9 & Q10:** Generating `(500, 501)` crashes `buildG (0, 500)` / `nodesQ10 !! 501` with an index-out-of-bounds error.
- **Cycle-safe `visited` set in Q10:** Without `nid \`elem\` visited`, `isReachableQ10 0 5` loops forever around `0 -> 1 -> 0`!
- **Cross-validate Q9 and Q10:** In GHCi, assert `[isReachableQ9 u v == isReachableQ10 u v | u <- ..., v <- ...]` is all `True`.

---

## 3. Practice Questions

> **Self-Contained Sample Paper Drill (20 mins per question)**
>
> [!WARNING]
> **`practise/Day25.hs` and `tests/TestDay25.hs` are OUT OF SCOPE:** They are legacy parser stubs. Write your solutions in a fresh `/tmp/SampleQ7_10.hs` and verify in GHCi with `:set -Wall`.

0. **Predict Before Running:** Without running GHCi, predict:
   - `altMap (+10) (+100) [0, 1, 2, 3, 4]`
   - `isReachableQ9 10 2`, `isReachableQ9 0 5`, and `isReachableQ9 500 0`
   - Whether `Node (Node (Node (Leaf 1) (Leaf 2)) (Leaf 3)) (Leaf 4)` vs `Node (Node (Node (Leaf 1) (Leaf 2)) (Node (Leaf 3) (Leaf 4))) (Node (Leaf 5) (Leaf 6))` is `balanced`.
   <details>
   <summary>Prediction Answers</summary>

   - `[10, 101, 12, 103, 14]`.
   - `isReachableQ9 10 2 == True` (`10 -> 11 -> 2`); `isReachableQ9 0 5 == False` (`0 -> 1 -> 0` cycle); `isReachableQ9 500 0 == False` (`500` has no outgoing edges because `n < 500` is false).
   - First tree: left subtree has `Node (Leaf 1) (Leaf 2)` (2) and `Leaf 3` (1) $\to$ diff 1 (ok), root has 3 vs 1 $\to$ diff 2 $\to$ `False`. Second tree: left has 4 leaves (2 vs 2), right has 2 leaves (1 vs 1), root diff `|4 - 2| = 2 > 1` $\to$ `False`!

   </details>

1. **Sample Q7 `[10]`:** Implement `altMap :: (a -> b) -> (a -> b) -> [a] -> [b]` and test it on empty lists, singletons, strings (`altMap id (const '*') "hello"`), and `[0,1,2,3,4]`.

2. **Sample Q8 `[10]`:** Implement `data Tree a = Leaf a | Node (Tree a) (Tree a)` with `leaves :: Tree a -> Int` and `balanced :: Tree a -> Bool`.
   - *Bonus efficiency challenge:* Write `balancedFast :: Tree a -> Bool` in $O(n)$ single traversal using `Maybe Int` (returning `Nothing` on the first unbalanced subtree).

3. **Sample Q9 `[10]` (`Data.Graph`):** Build `graphQ9` on `0..500` using `Data.Graph.buildG` and implement `isReachableQ9 :: Int -> Int -> Bool` with bounds protection.

4. **Sample Q10 `[10]` (Cyclic Graph):** Build the exact same `0..500` graph via **tying the knot** (`CNode` + `nodesQ10`) and implement cycle-safe `isReachableQ10 :: Int -> Int -> Bool`. Verify in GHCi that `isReachableQ9 u v == isReachableQ10 u v` across at least 25 `(u, v)` pairs (including `0`, `1`, `10`, `25`, `499`, `500`, and out-of-range `-1`, `501`).

5. **Debug the Error:** Fix all 3 exam-losing bugs below:
   ```haskell
   import Data.Graph (Graph, buildG, reachable)

   data Tree a = Leaf a | Node (Tree a) (Tree a)
   leaves (Leaf _)   = 1
   leaves (Node l r) = leaves l + leaves r

   -- Bug 1: misses unbalanced subtrees!
   badBalanced :: Tree a -> Bool
   badBalanced (Leaf _)   = True
   badBalanced (Node l r) = abs (leaves l - leaves r) <= 1

   -- Bug 2: out-of-bounds crash on 500!
   badGraph :: Graph
   badGraph = buildG (0, 500) $
     [(n, n + 1) | n <- [0, 2 .. 500]] ++ [(n, n `div` 5) | n <- [1, 3 .. 499]]

   -- Bug 3: infinite loop on cycles!
   data CNode = CNode Int [CNode]
   badReach :: CNode -> Int -> Bool
   badReach (CNode nid nbrs) target
     | nid == target = True
     | otherwise     = any (\nb -> badReach nb target) nbrs
   ```

- **Edge Cases to Test:**
  - `altMap (+1) (*10) [] == []` and `altMap (+1) (*10) [7] == [8]`.
  - Unbalanced-inside-balanced tree: `Node (Node (Node (Leaf 1) (Leaf 2)) (Node (Leaf 3) (Leaf 4))) (Node (Node (Leaf 5) (Leaf 6)) (Leaf 7))` — root has `4` vs `3` leaves (diff `1`), left subtree has `2` vs `2`, right has `2` vs `1` $\implies$ `True`; whereas `Node (Node (Node (Node (Leaf 1) (Leaf 2)) (Leaf 3)) (Leaf 4)) (Node (Leaf 5) (Node (Leaf 6) (Leaf 7)))` has `4` vs `3` at root, yet `3` vs `1` inside left subtree $\implies$ `False`!
  - `isReachableQ9 500 500 == True` (0-length path from a node to itself) and `isReachableQ10 500 500 == True`.
  - Out-of-bounds `isReachableQ9 (-1) 0 == False` and `isReachableQ10 0 501 == False`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
:set -Wall
> altMap (+10) (+100) [0,1,2,3,4 :: Int]
[10,101,12,103,14]
> let okT = Node (Node (Leaf 1) (Leaf 2)) (Leaf (3 :: Int))
> balanced okT
True
> let badSub = Node (Node (Node (Node (Leaf 1) (Leaf 2)) (Leaf 3)) (Leaf 4)) (Node (Leaf 5) (Node (Leaf 6) (Leaf (7 :: Int))))
> balanced badSub
False
> isReachableQ9 10 2
True
> isReachableQ9 0 5
False
> isReachableQ9 500 0
False
> isReachableQ9 4 0
True
> and [isReachableQ9 u v == isReachableQ10 u v | u <- [0,1,4,10,25,499,500], v <- [0,1,2,5,500]]
True
```

</details>

<details>
<summary>Solutions</summary>

```haskell
-- SampleQ7_10.hs
module SampleQ7_10 where

import Data.Graph (Graph, buildG, reachable)

-- Q7
altMap :: (a -> b) -> (a -> b) -> [a] -> [b]
altMap _ _ []     = []
altMap f g (x:xs) = f x : altMap g f xs

-- Q8
data Tree a = Leaf a | Node (Tree a) (Tree a) deriving (Show, Eq)

leaves :: Tree a -> Int
leaves (Leaf _)   = 1
leaves (Node l r) = leaves l + leaves r

balanced :: Tree a -> Bool
balanced (Leaf _)   = True
balanced (Node l r) = abs (leaves l - leaves r) <= 1 && balanced l && balanced r

-- Optional O(n) version:
balancedFast :: Tree a -> Bool
balancedFast t = case check t of
  Nothing -> False
  Just _  -> True
  where
    check (Leaf _) = Just 1
    check (Node l r) = do
      nl <- check l
      nr <- check r
      if abs (nl - nr) <= 1 then Just (nl + nr) else Nothing

-- Q9
edges0500 :: [(Int, Int)]
edges0500 =
  [(n, n + 1)     | n <- [0, 2 .. 498]] ++
  [(n, n `div` 5) | n <- [1, 3 .. 499]]

graphQ9 :: Graph
graphQ9 = buildG (0, 500) edges0500

isReachableQ9 :: Int -> Int -> Bool
isReachableQ9 u v
  | u < 0 || u > 500 || v < 0 || v > 500 = False
  | otherwise = v `elem` reachable graphQ9 u

-- Q10
data CNode = CNode Int [CNode]

nodesQ10 :: [CNode]
nodesQ10 = [CNode n (nexts n) | n <- [0..500]]
  where
    nexts n
      | even n && n < 500 = [nodesQ10 !! (n + 1)]
      | odd n             = [nodesQ10 !! (n `div` 5)]
      | otherwise         = []

isReachableQ10 :: Int -> Int -> Bool
isReachableQ10 u v
  | u < 0 || u > 500 || v < 0 || v > 500 = False
  | otherwise = search [nodesQ10 !! u] []
  where
    search [] _ = False
    search (CNode nid nbrs : queue) visited
      | nid == v           = True
      | nid `elem` visited = search queue visited
      | otherwise          = search (nbrs ++ queue) (nid : visited)
```

**Debug the Error (Fixes):**
1. Add `&& badBalanced l && badBalanced r` to `badBalanced`.
2. Change `[0, 2 .. 500]` to `[0, 2 .. 498]` because the rule says `N < 500`.
3. Thread a `visited :: [Int]` list through `badReach` so revisited nodes stop immediately instead of looping.

</details>
