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

---

## 3. Practice Questions

1. **Adjacency Graph Operations:** Given `type Graph a = [(a, [a])]`:
   - Write `bfs :: Eq a => Graph a -> a -> [a]`.
   - Write `hasPath :: Eq a => Graph a -> a -> a -> Bool`.
   - Write `allPaths :: Eq a => Graph a -> a -> a -> [[a]]` (all simple paths without repeating a vertex).
   - Write `hasCycle :: Eq a => Graph a -> Bool` for a directed graph (careful: visiting an already-finished node in a DAG like `A->B, A->C, B->C` is **not** a cycle—distinguish `visiting` / active path vs `visited`!).
2. **Tying the Knot:**
   - Construct a doubly-linked circular ring or a 4-node directed cyclic graph using `data CNode a = CNode Int a [CNode a]` (with unique `Int` IDs).
   - Write `collectIDs :: CNode a -> [(Int, a)]` using a `[Int]` visited list so it terminates cleanly on cycles!
3. **Weighted Graph:** Extend `Graph` to `[(a, [(a, Int)])]` and write `shortestPath` (Dijkstra or Bellman-style relaxation on small graphs).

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
