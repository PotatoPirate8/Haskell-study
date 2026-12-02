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

### Key Tricks for Today's Practice
- **`ufold` is just `foldr` for `Gr`:** Replace `Empty` with the base value and `(c :& g)` with `f c (ufold f base g)`. Then `nodes` and `gmap` become 1-liners!
- **Why `match` must clean *both* halves of `Gr`:** In `c :& g`, edges touching `target` may appear inside `target`'s own `Context` (pointing into `g`) **or** inside outer contexts above `target`. Collect those incident edges into `target`'s returned `Context` and filter `(/= target) . snd` out of every remaining context.
- **Reversing a graph with `gmap`:** Reversing every directed edge simply swaps each context's `inEdges` and `outEdges` tuple slots: `(\(inE, v, lbl, outE) -> (outE, v, lbl, inE))`.
- **BFS via `match`:** Identical to `dfsInd`, except append outgoing neighbors to the **back** of the queue (`vs ++ map snd out`).

---

## 3. Practice Questions

> **Starter File:** [Day13.hs](../practise/Day13.hs) | **Run Tests:** `./tests/run_day.sh 13`

0. **Predict Before Running:**
   - Why does `dfsInd` terminate on a 3-node cycle without a `visited` list?
   - If `match 1 g` returns `(Just ctx, g')`, can node `1` appear anywhere inside `g'` (as a node or edge endpoint)?
   <details>
   <summary>Prediction Answers</summary>

   - Every successful `match` removes the matched node from `g'`, making `g'` strictly smaller on each visit.
   - No—`match` must strip `1` *and* all edges incident to `1` from `g'`.

   </details>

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
4. **Debug the Broken Code:** What happens on a cycle `1 -> 2 -> 1` if `match` leaves `((), 1)` inside node `2`'s `Adj` list in `g'`?
   ```haskell
   matchBad t (c@(_, v, _, _) :& g)
     | v == t    = (Just c, g)   -- BUG: didn't strip edges touching t from g!
     | otherwise = let (m, g') = matchBad t g in (m, c :& g')
   ```
   <details>
   <summary>Debug Fix</summary>

   - `g` still has edges pointing to `1` in outer/remaining contexts (`match` returns `Nothing` later, or `indeg`/`outdeg` sees stale edges, and `grev` keeps dangling edges). Strip `(/= t) . snd` from every remaining context and collect incident edges into `t`'s returned `Context`.

   </details>

- **Edge Cases to Test:** Missing node `match 99 cycleGr`, `Empty` graph (`isEmpty == True`), self-loop `1 -> 1`, and `outdeg v (grev g) == indeg v g`.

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

<details>
<summary>Solutions</summary>

1. **Inductive Graph Primitives:**
   ```haskell
   type Node = Int
   type Adj b = [(b, Node)]
   type Context a b = (Adj b, Node, a, Adj b)
   data Gr a b = Empty | Context a b :& Gr a b deriving (Show, Eq)
   infixr 5 :&

   isEmpty :: Gr a b -> Bool
   isEmpty Empty = True
   isEmpty _     = False

   ufold :: (Context a b -> c -> c) -> c -> Gr a b -> c
   ufold _ base Empty    = base
   ufold f base (c :& g) = f c (ufold f base g)

   nodes :: Gr a b -> [Node]
   nodes = ufold (\(_, v, _, _) acc -> v : acc) []

   match :: Node -> Gr a b -> (Maybe (Context a b), Gr a b)
   match _ Empty = (Nothing, Empty)
   match target (c@(inE, v, lbl, outE) :& g)
     | v == target =
         let (extraIn, extraOut, gClean) = stripNode target g
             selfEdges = [(b, target) | (b, u) <- outE, u == target]
                      ++ [(b, target) | (b, u) <- inE,  u == target]
             inClean   = [(b, u) | (b, u) <- inE,  u /= target] ++ extraIn
             outClean  = [(b, u) | (b, u) <- outE, u /= target] ++ extraOut ++ take 1 selfEdges
         in (Just (inClean, v, lbl, outClean), gClean)
     | otherwise =
         case match target g of
           (Nothing, g') -> (Nothing, c :& g')
           (Just (mIn, mv, mLbl, mOut), g') ->
             let toTarget   = [(b, v) | (b, u) <- outE, u == target]
                 fromTarget = [(b, v) | (b, u) <- inE,  u == target]
                 c' = ( filter ((/= target) . snd) inE
                      , v
                      , lbl
                      , filter ((/= target) . snd) outE
                      )
             in (Just (mIn ++ toTarget, mv, mLbl, mOut ++ fromTarget), c' :& g')
     where
       stripNode _ Empty = ([], [], Empty)
       stripNode t ((i, u, l, o) :& rest) =
         let (ei, eo, rest') = stripNode t rest
             toT   = [(b, u) | (b, w) <- o, w == t]
             fromT = [(b, u) | (b, w) <- i, w == t]
             i'    = filter ((/= t) . snd) i
             o'    = filter ((/= t) . snd) o
         in (toT ++ ei, fromT ++ eo, (i', u, l, o') :& rest')
   ```
2. **Algorithms via `match` and `ufold`:**
   ```haskell
   bfsInd :: [Node] -> Gr a b -> [Node]
   bfsInd []     _     = []
   bfsInd _      Empty = []
   bfsInd (v:vs) g =
     case match v g of
       (Nothing, g')             -> bfsInd vs g'
       (Just (_, _, _, out), g') -> v : bfsInd (vs ++ map snd out) g'

   indeg :: Node -> Gr a b -> Int
   indeg v g = case fst (match v g) of
     Nothing             -> 0
     Just (inE, _, _, _) -> length inE

   outdeg :: Node -> Gr a b -> Int
   outdeg v g = case fst (match v g) of
     Nothing              -> 0
     Just (_, _, _, outE) -> length outE

   gmap :: (Context a b -> Context c d) -> Gr a b -> Gr c d
   gmap f = ufold (\c acc -> f c :& acc) Empty

   grev :: Gr a b -> Gr a b
   grev = gmap (\(inE, v, lbl, outE) -> (outE, v, lbl, inE))
   ```
3. **Trace Exercise (`1 -> 2 -> 3 -> 1`):**
   - Start: `dfsInd [1] g`, where `g` has nodes `{1, 2, 3}` with edges `1->2, 2->3, 3->1`.
   - Step 1: `match 1 g` returns `out = [2]` and `g1` containing `{2, 3}` with edge `2->3` (all edges touching `1` removed). Emits `1`, recurses `dfsInd [2] g1`.
   - Step 2: `match 2 g1` returns `out = [3]` and `g2` containing `{3}` (no edges). Emits `2`, recurses `dfsInd [3] g2`.
   - Step 3: `match 3 g2` returns `out = []` (since `1` was already removed!) and `g3 = Empty`. Emits `3`, recurses `dfsInd [] Empty = []`.
   - Result: `[1, 2, 3]` (terminates without any `visited` list!).

**Alternative Solutions (Direct Structural Recursion on `Gr`, without `ufold`/`gmap`):**
```haskell
nodesRec :: Gr a b -> [Node]
nodesRec Empty               = []
nodesRec ((_, v, _, _) :& g) = v : nodesRec g

gmapRec :: (Context a b -> Context c d) -> Gr a b -> Gr c d
gmapRec _ Empty    = Empty
gmapRec f (c :& g) = f c :& gmapRec f g

grevRec :: Gr a b -> Gr a b
grevRec Empty                     = Empty
grevRec ((inE, v, lbl, outE) :& g) = (outE, v, lbl, inE) :& grevRec g
```

</details>
