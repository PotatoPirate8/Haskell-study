[← Previous: Day 12](day-12.md) | [Index](../README.md) | [Next: Day 14 →](day-14.md)

# Day 13 — Inductive Graphs

- **Phase:** 3 — Graphs, Proofs, Laziness & Lambda Calculus
- **Syllabus:** Week 6 (Lectures 16–18, Lab 11–12)
- **Topics:** Inductive Graphs
- **Target Time:** 1.5–2 hours

---

## 1. Reading Material

- **Course Notes:** Week 6 Lectures 16–18 (Inductive Graphs) & Lab 11–12.
- **Supplementary Reading (Optional):**
  - Martin Erwig, *"Inductive Graphs and Functional Graph Algorithms"* (JFP 2001) — the foundational paper behind Haskell's `fgl` library; check the core `Context`, `Empty`, `(&)` and `match` definitions against your lecture slides.

---

## 2. How It Works

### Why Inductive Graphs?
Lists and trees are easy in Haskell because we can **pattern match** on `(x:xs)` or `Node x l r` and recurse on a strictly smaller substructure. Standard adjacency-list graphs don't naturally shrink as you recurse—so you need a `visited` set everywhere.

**Inductive graphs** (Erwig's model) fix this by constructing and deconstructing a graph one **node context** at a time!

### Core Model (`Context`, `(&)`, `match`)
A `Context` for a node `v` contains:
- **Incoming edges** from existing nodes in the remaining graph (`Adj b`)
- **The node ID and its label** (`(Node, a)`)
- **Outgoing edges** to existing nodes in the remaining graph (`Adj b`)

```haskell
type Node = Int
type Adj b = [(b, Node)]         -- (edge label, neighbor node)
type Context a b = (Adj b, Node, a, Adj b)

-- Graph built inductively from Empty and (&) ("embed context into graph")
data Gr a b
  = Empty
  | Context a b :& Gr a b
  deriving (Show, Eq)
```
When you **decompose** a graph at node `v` using `match :: Node -> Gr a b -> (Maybe (Context a b), Gr a b)`:
- You extract `v`'s `Context` (`(inEdges, v, label, outEdges)`).
- You get back a **strictly smaller graph** `g'` with `v` and all its incident edges removed!
- Because `g'` no longer contains `v`, **cycles cannot cause infinite recursion** when algorithms recurse on `g'`!

Example: Depth-first traversal via `match` (no explicit `visited` set needed!):
```haskell
dfsInd :: [Node] -> Gr a b -> [Node]
dfsInd []     _     = []
dfsInd _      Empty = []
dfsInd (v:vs) g =
  case match v g of
    (Nothing, g')              -> dfsInd vs g'
    (Just (_, _, _, out), g')  -> v : dfsInd (map snd out ++ vs) g'
```
Look at why `dfsInd` always terminates: every successful `match` removes `v` from `g`, making `g'` strictly smaller!

### Common Pitfalls
- **Self-loops in `Context`:** If `v` has an edge to itself, inserting/matching `v` must handle `(label, v)` consistently (not duplicating or losing the self-edge, and removing it from `g'` during `match`).
- **Assuming `(&)` pattern matches arbitrarily:** Unlike lists where `(x:xs)` matches the head, `match v g` searches `g` for *any* specified node `v` and rebuilds the remaining graph `g'` without `v` (adjusting remaining contexts so edges touching `v` are removed).

---

## 3. Practice Questions

> **Note:** Compare your lecture's exact `Gr`/`Context`/`match` signatures (e.g., whether edges are directed/labeled or unweighted) and adapt the types below to match your Lab 11–12 definitions.

1. **Implement Inductive Graph Primitives:**
   - Implement `isEmpty :: Gr a b -> Bool`, `nodes :: Gr a b -> [Node]`, and `ufold :: (Context a b -> c -> c) -> c -> Gr a b -> c` (graph fold!).
   - Implement `match :: Node -> Gr a b -> (Maybe (Context a b), Gr a b)` cleanly on your `Gr` representation (test with cycles and self-loops!).
2. **Algorithms via `match` and `ufold`:**
   - Implement `bfsInd :: [Node] -> Gr a b -> [Node]` using `match`.
   - Implement `indeg :: Node -> Gr a b -> Int` and `outdeg :: Node -> Gr a b -> Int`.
   - Implement `gmap :: (Context a b -> Context c d) -> Gr a b -> Gr c d` using `ufold`.
   - Implement `grev :: Gr a b -> Gr a b` (reverse all edges) in one line using `gmap`!
3. **Trace Exercise:** Hand-trace `dfsInd [1] g` on a 3-node cycle `1 -> 2 -> 3 -> 1`, showing `g'` after each `match`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
-- On a cycle 1 -> 2 -> 3 -> 1:
> dfsInd [1] cycleGr
[1,2,3]
-- Verify reverse edges swaps in-degree and out-degree:
> outdeg 1 (grev cycleGr) == indeg 1 cycleGr
True
```

</details>
