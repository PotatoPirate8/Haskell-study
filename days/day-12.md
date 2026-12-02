[← Previous: Day 11](day-11.md) | [Index](../README.md) | [Next: Day 13 →](day-13.md)

# Day 12 — Graphs & Cyclic Graphs in Haskell

- **Phase:** 3 — Graphs, Proofs, Laziness & Lambda Calculus
- **Syllabus:** Week 6 (Lectures 16–18, Lab 11–12)
- **Topics:** Graphs in Haskell, Cyclic Graphs
- **Target Time:** 1.5–2 hours

---

## 1. Reading Material

- **Course Notes:** Week 6 Lectures 16–18 (Graphs in Haskell, Cyclic Graphs) & Lab 11–12 (*Graphs, Equations and Evaluation*).
- **Supplementary Reading (Optional):**
  - Haskell Wiki: *Tying the Knot* (using laziness for cyclic data structures).
  - *Algorithms: A Functional Programming Approach* (Fethi Rabhi & Guy Lapalme) — Graph representations chapter, if referenced in your course.

---

## 2. How It Works

### Graph Representations in Haskell
Without mutable pointers, standard graph representations include:
1. **Edge list:** `type Graph a = ([a], [(a, a)])` (vertices, edges)
2. **Adjacency list:** `type AdjGraph a = [(a, [a])]`
3. **Transition function:** `type FnGraph a = a -> [a]`

Example adjacency-list traversal with a `visited` list to avoid infinite loops on cycles:
```haskell
type Graph a = [(a, [a])]

neighbors :: Eq a => a -> Graph a -> [a]
neighbors v g = maybe [] id (lookup v g)

dfs :: Eq a => Graph a -> a -> [a]
dfs g start = reverse (go [] [start])
  where
    go visited [] = visited
    go visited (v:vs)
      | v `elem` visited = go visited vs
      | otherwise        = go (v : visited) (neighbors v g ++ vs)
```
Note: Using `vs ++ neighbors v g` (a queue) instead of `neighbors v g ++ vs` (a stack) turns DFS into **BFS**!

### Cyclic Graphs ("Tying the Knot")
Because Haskell is **lazy**, a node value can refer directly to other nodes—even creating a cycle via mutually recursive `let`/`where` bindings:
```haskell
data CNode a = CNode a [CNode a]

-- A 3-node cycle: 1 -> 2 -> 3 -> 1
cycleGraph :: CNode Int
cycleGraph = n1
  where
    n1 = CNode 1 [n2]
    n2 = CNode 2 [n3]
    n3 = CNode 3 [n1]
```
**Crucial warning:** Never call `deriving (Show)` or naive `Eq` on a cyclic `CNode`—printing or comparing it structurally will loop forever unless you limit depth or track visited node IDs!

### Common Pitfalls
- **Infinite recursion on cyclic graphs:** Forgetting the `visited` set in `dfs`, `bfs`, or `hasPath` causes stack overflow / non-termination on any cycle.
- **Calling `show` on a tied-the-knot cyclic structure:** In GHCi, typing `cycleGraph` prints forever (`Ctrl+C` to stop). Write a bounded printer `takeDepth :: Int -> CNode a -> ...` or node-ID-based traversal instead.

### Key Tricks for Today's Practice
- **Stack vs. Queue = DFS vs. BFS:** In the worklist loop, `neighbors v g ++ vs` explores depth-first; `vs ++ neighbors v g` explores breadth-first.
- **Simple paths (`allPaths`):** Track `visited` *only along the current path* (not globally!), so shared nodes in diamonds (`A->B->D` and `A->C->D`) can be revisited on different branches.
- **3-color cycle detection (`hasCycle`):** Maintain *two* sets: `visiting` (active recursion stack—a back-edge here is a cycle!) and `visited` (completely finished nodes—skip without flagging a cycle).
- **Tying the knot safely:** Give each `CNode` a unique `Int` ID and check `nid `elem` seen` before recursing into `nexts`.
- **Dijkstra on small graphs:** Keep a frontier of `(cost, reversedPath)` pairs, pick the minimum cost via `minimumBy (comparing fst)`, skip already-settled nodes, and push `(dist + w, nxt : path)`.

---

## 3. Practice Questions

> **Starter File:** [Day12.hs](../practise/Day12.hs) | **Run Tests:** `./tests/run_day.sh 12`

0. **Predict Before Running:**
   - Is `[('A',['B','C']), ('B',['D']), ('C',['D']), ('D',[])]` cyclic? Why or why not?
   - What happens if you type `cycle4` directly into GHCi when `CNode` derives `Show`?
   <details>
   <summary>Prediction Answers</summary>

   - No—it is a directed acyclic diamond (`D` is reached twice, not an ancestor on the active path).
   - Infinite output until you hit `Ctrl+C`, because `CNode` references itself cyclically.

   </details>

1. **Adjacency Graph Operations:** Given `type Graph a = [(a, [a])]`:
   - Write `bfs :: Eq a => Graph a -> a -> [a]`.
   - Write `hasPath :: Eq a => Graph a -> a -> a -> Bool`.
   - Write `allPaths :: Eq a => Graph a -> a -> a -> [[a]]` (all simple paths without repeating a vertex).
   - Write `hasCycle :: Eq a => Graph a -> Bool` for a directed graph (careful: visiting an already-finished node in a DAG like `A->B, A->C, B->C` is **not** a cycle—distinguish `visiting` / active path vs `visited`!).
2. **Tying the Knot:**
   - Construct a doubly-linked circular ring or a 4-node directed cyclic graph using `data CNode a = CNode Int a [CNode a]` (with unique `Int` IDs).
   - Write `collectIDs :: CNode a -> [(Int, a)]` using a `[Int]` visited list so it terminates cleanly on cycles!
3. **Weighted Graph:** Extend `Graph` to `[(a, [(a, Int)])]` and write `shortestPath` (Dijkstra or Bellman-style relaxation on small graphs).
4. **Debug the Broken Code:** Why does `hasCycleBad` return `True` on a cycle-free diamond DAG?
   ```haskell
   hasCycleBad g = go [] (map fst g)
     where
       go _ [] = False
       go vis (v:vs)
         | v `elem` vis = True
         | otherwise    = go (v : vis) (neighbors v g ++ vs)
   ```
   <details>
   <summary>Debug Fix</summary>

   - `hasCycleBad` merges `visiting` (active DFS recursion stack) and `visited` (finished nodes) into one list, flagging shared diamond node `'D'` as a cycle. Track `visiting` and `visited` separately!

   </details>

- **Edge Cases to Test:** Diamond DAG (`hasCycle == False`), self-loop `('A', ['A'])` (`hasCycle == True`), unreachable target (`hasPath dag 'D' 'A' == False`), and disconnected nodes.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> let g = [('A',['B','C']), ('B',['D']), ('C',['D']), ('D',[])]
> hasCycle g
False
> let g2 = [('A',['B']), ('B',['C']), ('C',['A'])]
> hasCycle g2
True
> allPaths g 'A' 'D'
[['A','B','D'],['A','C','D']]
```

</details>

<details>
<summary>Solutions</summary>

1. **Adjacency Graph Operations:**
   ```haskell
   type Graph a = [(a, [a])]

   neighbors :: Eq a => a -> Graph a -> [a]
   neighbors v g = maybe [] id (lookup v g)

   bfs :: Eq a => Graph a -> a -> [a]
   bfs g start = reverse (go [] [start])
     where
       go visited [] = visited
       go visited (v:vs)
         | v `elem` visited = go visited vs
         | otherwise        = go (v : visited) (vs ++ neighbors v g)

   hasPath :: Eq a => Graph a -> a -> a -> Bool
   hasPath g start target = target `elem` bfs g start

   allPaths :: Eq a => Graph a -> a -> a -> [[a]]
   allPaths g start target = go [start] start
     where
       go visited curr
         | curr == target = [[curr]]
         | otherwise      =
             [ curr : path
             | nxt <- neighbors curr g
             , nxt `notElem` visited
             , path <- go (nxt : visited) nxt
             ]

   hasCycle :: Eq a => Graph a -> Bool
   hasCycle g = any (\v -> fst (dfsCycle [] [] v)) (map fst g)
     where
       dfsCycle visiting visited v
         | v `elem` visiting = (True, visited)
         | v `elem` visited  = (False, visited)
         | otherwise         =
             let visiting' = v : visiting
                 step (found, vis) u
                   | found     = (True, vis)
                   | otherwise = dfsCycle visiting' vis u
                 (foundCycle, visAfter) = foldl step (False, visited) (neighbors v g)
             in (foundCycle, v : visAfter)
   ```
2. **Tying the Knot:**
   ```haskell
   data CNode a = CNode Int a [CNode a]

   cycle4 :: CNode String
   cycle4 = n1
     where
       n1 = CNode 1 "A" [n2]
       n2 = CNode 2 "B" [n3]
       n3 = CNode 3 "C" [n4]
       n4 = CNode 4 "D" [n1]

   collectIDs :: CNode a -> [(Int, a)]
   collectIDs root = reverse (snd (go [] [] root))
     where
       go seen acc (CNode nid val nexts)
         | nid `elem` seen = (seen, acc)
         | otherwise       = foldl (\(s, a) c -> go s a c) (nid : seen, (nid, val) : acc) nexts
   ```
3. **Weighted Graph (`shortestPath`):**
   ```haskell
   import Data.List (minimumBy)
   import Data.Ord (comparing)

   type WGraph a = [(a, [(a, Int)])]

   shortestPath :: Eq a => WGraph a -> a -> a -> Maybe (Int, [a])
   shortestPath g start target = dijkstra [] [(0, [start])]
     where
       wNeighbors v = maybe [] id (lookup v g)
       dijkstra _ [] = Nothing
       dijkstra visited frontier =
         let best@(dist, path) = minimumBy (comparing fst) frontier
             curr = head path
             rest = filter (/= best) frontier
         in if curr == target
              then Just (dist, reverse path)
              else if curr `elem` visited
                then dijkstra visited rest
                else let nexts = [ (dist + w, nxt : path)
                                 | (nxt, w) <- wNeighbors curr
                                 , nxt `notElem` visited
                                 ]
                     in dijkstra (curr : visited) (nexts ++ rest)
   ```

**Alternative Solutions (Explicit Recursive Helpers, without `lookup`/`reverse`/`foldl`/`any`/`elem`):**
```haskell
elemRec :: Eq a => a -> [a] -> Bool
elemRec _ []     = False
elemRec x (y:ys) = x == y || elemRec x ys

revRec :: [a] -> [a]
revRec = go []
  where
    go acc []     = acc
    go acc (x:xs) = go (x:acc) xs

lookupAdj :: Eq a => a -> Graph a -> [a]
lookupAdj _ [] = []
lookupAdj v ((u, ns):rest)
  | v == u    = ns
  | otherwise = lookupAdj v rest

bfsRec :: Eq a => Graph a -> a -> [a]
bfsRec g start = revRec (go [] [start])
  where
    go visited [] = visited
    go visited (v:vs)
      | elemRec v visited = go visited vs
      | otherwise         = go (v : visited) (vs ++ lookupAdj v g)

hasCycleRec :: Eq a => Graph a -> Bool
hasCycleRec = checkRoots
  where
    checkRoots []            = False
    checkRoots ((v, _):rest) = fst (visit [] [] v) || checkRoots rest

    visit visiting visited v
      | elemRec v visiting = (True, visited)
      | elemRec v visited  = (False, visited)
      | otherwise          =
          let (found, vis') = visitList (v : visiting) visited (lookupAdj v g)
          in (found, v : vis')

    visitList _ vis [] = (False, vis)
    visitList visiting vis (u:us) =
      let (found, vis') = visit visiting vis u
      in if found then (True, vis') else visitList visiting vis' us
```

</details>
