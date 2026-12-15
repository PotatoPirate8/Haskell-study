[← Day 12](day-12.md) | [Index](../README.md) | [Day 14 →](day-14.md)

# Day 13 — Indexed Graphs (`Data.Array`/`Data.Graph`) & Cyclic Graphs ("Tying the Knot")

- **Phase:** 3 — Graphs & Applicatives
- **Syllabus:** Week 9 (`Haskell_Lecture_24.pdf`) & Week 10 (`CYCLIC GRAPH PRACTICE EXAMPLE.pdf`)
- **Slides & PDFs:** [Haskell_Lecture_24.pdf](../slides/Week%209%20Lectures/Haskell_Lecture_24.pdf), [CYCLIC GRAPH PRACTICE EXAMPLE.pdf](../slides/Week%2010%20Lectures/CYCLIC%20GRAPH%20PRACTICE%20EXAMPLE.pdf)
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) (§§6.2, 7.4)
- **Target Time:** 2 hours

---

## 1. Reading Material

- **Course Notes:** [Haskell_Lecture_24.pdf](../slides/Week%209%20Lectures/Haskell_Lecture_24.pdf) and [CYCLIC GRAPH PRACTICE EXAMPLE.pdf](../slides/Week%2010%20Lectures/CYCLIC%20GRAPH%20PRACTICE%20EXAMPLE.pdf).
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md §7.4](../SYNTAX_AND_TECHNIQUES.md#74-three-graph-representations-w9-l24-w10-l25-cycex-index-inddecomp) & [§11 (Sample Q9–Q10)](../SYNTAX_AND_TECHNIQUES.md#11-sample-question-paper-patterns--exam-strategy-sample-q1q10).

---

## 2. How It Works

### 1. Indexed Graphs (`Data.Array`, `Data.Graph`)
In the **indexed (table) approach**, a graph is an immutable array indexed by `Vertex` (`Int`) mapping each node ID to its list of adjacent node IDs:

```haskell
import Data.Array
import Data.Graph (Vertex)  -- type Vertex = Int

type Table a = Array Vertex a
type Graph   = Table [Vertex]   -- Array Vertex [Vertex]
```

Key primitives:
- `array :: Ix i => (i, i) -> [(i, e)] -> Array i e` — builds an array from `(low, high)` bounds and association pairs.
- `(!) :: Ix i => Array i e -> i -> e` — $O(1)$ lookup by vertex ID.
- `indices :: Ix i => Array i e -> [i]` — all valid vertex IDs.

```haskell
emptyGraph :: Graph
emptyGraph = array (0, 2) [(i, []) | i <- [0..2]]

myGraph :: Graph
myGraph = array (0, 4)
  [ (0, [1, 2])
  , (1, [2, 3])
  , (2, [3])
  , (3, [])
  , (4, [0, 3])
  ]

edges :: Graph -> [(Vertex, Vertex)]
edges g = [(u, v) | u <- indices g, v <- g ! u]
```

**Limitations of Indexed Graphs:**
- **Non-structural & immutable:** You cannot pattern-match or incrementally add/remove nodes (`Data.Array` rebuilds on updates).
- **No edge labels in `Table [Vertex]`:** Only stores target IDs unless you change the table element type.
- Algorithms are array-index traversals rather than structural recursion.

---

### 2. Cyclic Graphs ("Tying the Knot")
In C or Java, cyclic structures mutate a pointer (`xs->tail = xs`). In pure, immutable Haskell, **lazy evaluation** lets a `let` or `where` binding refer to **itself**! Evaluating the outer constructor allocates a thunk whose pointer points back to the same heap object:

```haskell
repeat' :: a -> [a]
repeat' x = let xs = x : xs in xs

cyclic :: [Int]
cyclic =
  let x = 0 : y
      y = 1 : x
  in x
-- take 5 cyclic == [0, 1, 0, 1, 0]
```

#### Doubly Linked List (`DLList`)
Each node points both backward (`prev`) and forward (`next`). A helper passes `prev` forward while tying `cur` back into the recursive call:
```haskell
data DLList a = Empty | Node a (DLList a) (DLList a)

mkDLList' :: [a] -> DLList a -> DLList a
mkDLList' []     _    = Empty
mkDLList' (x:xs) prev =
  let cur = Node x prev (mkDLList' xs cur)
  in cur

mkDLList :: [a] -> DLList a
mkDLList xs = mkDLList' xs Empty
```

#### Cyclic Graphs from Adjacency Tables (`mkGraph`, `mkGGraph`)
Build a lazy list `table'` of graph nodes where each node's neighbours are looked up inside `table'` itself:

```haskell
-- 1. Single outgoing edge per node
data Graph a = GNode a (Graph a)

mkGraph :: [(a, Int)] -> Graph a
mkGraph table = table' !! 0
  where
    table' :: [Graph a]
    table' = map (\(x, n) -> GNode x (table' !! n)) table

-- 2. Multiple outgoing edges per node
data GGraph a = GGNode a [GGraph a]

mkGGraph :: [(a, [Int])] -> GGraph a
mkGGraph table = table' !! 0
  where
    table' = map (\(x, ns) -> GGNode x (map (table' !!) ns)) table
```

From `CYCLIC GRAPH PRACTICE EXAMPLE.pdf` (`CyclicGraph.hs`), stepping through a `Graph a` uses `takeValues`, `valueAt`, `Data.List.foldl'` (strict left fold to prevent thunk accumulation), and `mapM_`:
```haskell
import Data.List (foldl')

takeValues :: Int -> Graph a -> [a]
takeValues 0 _              = []
takeValues n (GNode x next) = x : takeValues (n - 1) next

valueAt :: Int -> Graph a -> a
valueAt 0 (GNode x _)    = x
valueAt n (GNode _ next) = valueAt (n - 1) next

countSteps :: Int -> Graph a -> Int
countSteps n g = foldl' (\acc _ -> acc + 1) 0 (takeValues n g)
```

**Pros & Cons of Cyclic Graphs:**
- **Pros:** Direct pointer-like traversal without index lookups; clean representation of infinite/cyclic state machines.
- **Cons:** Cannot easily inspect/modify individual nodes outside traversal from an entry node; cannot construct incrementally; **traversals loop forever unless you track a `visited` list of node IDs!**

### Key Tricks & Pitfalls
- **Slide Typo Warning (Lecture 24, Slide 30):** The `mkGGraph` slide writes `GNode x (map ...)` on the RHS instead of `GGNode x (map ...)`. Always use `GGNode`.
- **Cycle-safe traversal requires `visited`:** A cyclic node `CNode Int a [CNode a]` cannot be compared with `(==)` (structural `Eq` on cyclic graphs loops forever!), so track **unique node IDs (`Int`)** in `visited` (`collectIDs` in `Day12.hs`).
- **Two different `Graph` styles today:** `practise/Day12.hs` tests association-list adjacency graphs (`type Graph a = [(a, [a])]`, `CNode`, `WGraph`), while Lecture 24 teaches `Data.Array` (`Table [Vertex]`) and `DLList`/`mkGraph`/`mkGGraph`. Complete **both** the `Day12.hs` suite and the self-contained `Data.Array`/`DLList`/`mkGGraph` drills below!
- **`array` out-of-bounds / missing key:** Every index in `(lo, hi)` should have an entry in the association list passed to `array`, otherwise accessing an uninitialized index throws `Undefined array element`.

---

## 3. Practice Questions

> **Starter File:** [Day12.hs](../practise/Day12.hs) | **Run Tests:** `./tests/run_day.sh 12` (**Partial** — plus self-contained `Data.Array` / `DLList` / `mkGraph` drills below)

0. **Predict Before Running:** Without opening GHCi, predict:
   - What does `edges (array (0,2) [(0,[1,2]), (1,[2]), (2,[])])` return?
   - What does `takeValues 5 (mkGraph [("Alice", 1), ("Bob", 2), ("Charlie", 0)])` return?
   - What happens if you derive `Eq` on `data CNode a = CNode Int a [CNode a]` and evaluate `cycle4 == cycle4`?
   <details>
   <summary>Prediction Answers</summary>

   - `[(0,1),(0,2),(1,2)]`.
   - `["Alice","Bob","Charlie","Alice","Bob"]`.
   - It **diverges (infinite loop)** because structural `(==)` follows the cyclic `[CNode a]` children forever. Always compare by node ID (`Int`), never by whole cyclic node values!

   </details>

1. **Adjacency Graph Traversal (`Day12.hs`):** Implement `bfs :: Eq a => Graph a -> a -> [a]`, `hasPath :: Eq a => Graph a -> a -> a -> Bool`, `allPaths :: Eq a => Graph a -> a -> a -> [[a]]`, and `hasCycle :: Eq a => Graph a -> Bool` (cycle detection on directed graphs).
2. **Tying the Knot (`Day12.hs`):** Implement `cycle4 :: CNode String` (a 4-node cycle with IDs `1..4`) and `collectIDs :: CNode a -> [(Int, a)]` using a `seen` list of `Int` IDs so traversal terminates.
3. **Weighted Shortest Path (`Day12.hs`):** Implement `shortestPath :: Eq a => WGraph a -> a -> a -> Maybe (Int, [a])` using Dijkstra-style minimum-cost selection.
4. **Indexed `Data.Array` & Cyclic `mkDLList`/`mkGGraph` (Self-Contained `GraphsDrill.hs`):**
   - Build `myGraph :: Array Int [Int]` on `(0, 4)` from Lecture 24 (`0->[1,2]`, `1->[2,3]`, `2->[3]`, `3->[]`, `4->[0,3]`) and write `edges :: Array Int [Int] -> [(Int, Int)]`.
   - Implement `mkDLList` and `mkGGraph`, build `gg = mkGGraph [('a',[1,2]), ('b',[2]), ('c',[0])]`, and verify `DLList` backward/forward links and `GGraph` cycles in GHCi.
5. **Debug the Broken Code:** Fix the two bugs in this cyclic/indexed code:
   ```haskell
   import Data.Array

   badArr :: Array Int [Int]
   badArr = array (0, 3) [(0, [1]), (1, [2]), (2, [])]  -- missing 3!

   badCycleDFS :: Eq a => [(a, [a])] -> a -> [a]
   badCycleDFS g v = v : concatMap (badCycleDFS g) (maybe [] id (lookup v g))
   ```
- **Edge Cases to Test:** Disconnected graph (`hasPath dag 'D' 'A' == False`), DAG vs cyclic graph in `hasCycle`, self-loop `[('A', ['A'])]`, unreachable destination in `shortestPath`, and `mkDLList []`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> :l practise/Day12.hs
> let dag = [('A',['B','C']), ('B',['D']), ('C',['D']), ('D',[])]
> bfs dag 'A'
"ABCD"
> allPaths dag 'A' 'D'
["ABD","ACD"]
> hasCycle [('A',['B']), ('B',['C']), ('C',['A'])]
True
> collectIDs cycle4
[(1,"n1"),(2,"n2"),(3,"n3"),(4,"n4")]
> let wg = [('A',[('B',1),('C',4)]), ('B',[('C',2),('D',5)]), ('C',[('D',1)]), ('D',[])]
> shortestPath wg 'A' 'D'
Just (4,"ABCD")
```

</details>

<details>
<summary>Solutions</summary>

1. **Adjacency Graph Traversal (`Day12.hs`):**
   ```haskell
   bfs :: Eq a => Graph a -> a -> [a]
   bfs g start = go [start] []
     where
       go [] visited = reverse visited
       go (q:qs) visited
         | q `elem` visited = go qs visited
         | otherwise =
             let nexts = [n | n <- neighbors q g, n `notElem` visited]
             in go (qs ++ nexts) (q : visited)

   hasPath :: Eq a => Graph a -> a -> a -> Bool
   hasPath g src dst = dst `elem` bfs g src

   allPaths :: Eq a => Graph a -> a -> a -> [[a]]
   allPaths g src dst = go [src] src
     where
       go visited cur
         | cur == dst = [[cur]]
         | otherwise  =
             [ cur : path
             | nxt <- neighbors cur g
             , nxt `notElem` visited
             , path <- go (nxt : visited) nxt
             ]

   hasCycle :: Eq a => Graph a -> Bool
   hasCycle g = any (\v -> dfs [] v) (map fst g)
     where
       dfs path cur =
         any (\nxt -> nxt `elem` (cur : path) || dfs (cur : path) nxt) (neighbors cur g)
   ```
2. **Tying the Knot (`Day12.hs`):**
   ```haskell
   cycle4 :: CNode String
   cycle4 = n1
     where
       n1 = CNode 1 "n1" [n2]
       n2 = CNode 2 "n2" [n3]
       n3 = CNode 3 "n3" [n4]
       n4 = CNode 4 "n4" [n1]

   collectIDs :: CNode a -> [(Int, a)]
   collectIDs root = go [root] [] []
     where
       go [] _ acc = reverse acc
       go (CNode nid lbl ns : qs) seen acc
         | nid `elem` seen = go qs seen acc
         | otherwise       = go (qs ++ ns) (nid : seen) ((nid, lbl) : acc)
   ```
3. **Weighted Shortest Path (`Day12.hs`):**
   ```haskell
   shortestPath :: Eq a => WGraph a -> a -> a -> Maybe (Int, [a])
   shortestPath wg src dst = dijkstra [(0, [src])] []
     where
       dijkstra [] _ = Nothing
       dijkstra queue visited =
         let ((cost, revPath), rest) = pickMin queue
             cur = case revPath of
                     (c:_) -> c
                     []    -> error "empty path"
         in if cur == dst
              then Just (cost, reverse revPath)
              else if cur `elem` visited
                then dijkstra rest visited
                else
                  let nexts = case lookup cur wg of
                                Nothing -> []
                                Just es -> [(cost + w, nxt : revPath) | (nxt, w) <- es, nxt `notElem` visited]
                  in dijkstra (rest ++ nexts) (cur : visited)

       pickMin [x]    = (x, [])
       pickMin (x:xs) =
         let (m, ms) = pickMin xs
         in if fst x <= fst m then (x, m : ms) else (m, x : ms)
       pickMin [] = error "empty queue"
   ```
4. **Indexed `Data.Array` & Cyclic `DLList`/`GGraph` (`GraphsDrill.hs`):**
   ```haskell
   import Data.Array
   import Data.Graph (Vertex)

   type Table a = Array Vertex a
   type GraphIdx = Table [Vertex]

   myIdxGraph :: GraphIdx
   myIdxGraph = array (0, 4) [(0, [1, 2]), (1, [2, 3]), (2, [3]), (3, []), (4, [0, 3])]

   edgesIdx :: GraphIdx -> [(Vertex, Vertex)]
   edgesIdx g = [(u, v) | u <- indices g, v <- g ! u]

   data DLList a = DLEmpty | DLNode a (DLList a) (DLList a)

   mkDLList :: [a] -> DLList a
   mkDLList xs = go xs DLEmpty
     where
       go []     _    = DLEmpty
       go (y:ys) prev = let cur = DLNode y prev (go ys cur) in cur

   data GGraph a = GGNode a [GGraph a]

   mkGGraph :: [(a, [Int])] -> GGraph a
   mkGGraph table = table' !! 0
     where
       table' = map (\(x, ns) -> GGNode x (map (table' !!) ns)) table
   ```
5. **Debug Fixes:**
   - `badArr ! 3` crashes with `Undefined array element`; include `(3, [])` in the association list.
   - `badCycleDFS` tracks no `visited` set, so any cycle loops infinitely; pass `visited` and skip already-seen vertices.

</details>
