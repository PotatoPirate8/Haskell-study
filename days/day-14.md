[← Day 13](day-13.md) | [Index](../README.md) | [Day 15 →](day-15.md)

# Day 14 — Inductive Graphs (FGL: `Context`, `embed`, `(&)`, `match`, `gmap`)

- **Phase:** 3 — Graphs & Applicatives
- **Syllabus:** Week 10 (`Haskell_Lecture_25.pdf` + 2 Inductive Graph PDFs)
- **Slides & PDFs:** [Haskell_Lecture_25.pdf](../slides/Week%2010%20Lectures/Haskell_Lecture_25.pdf), [Example Graph using Inductive Approach.pdf](../slides/Week%2010%20Lectures/Example%20Graph%20using%20Inductive%20Approach.pdf), [Example Decomposing Graph using Inductive Approach.pdf](../slides/Week%2010%20Lectures/Example%20Decomposing%20Graph%20using%20Inductive%20Approach.pdf)
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) (§7.4)
- **Target Time:** 2 hours

---

## 1. Reading Material

- **Course Notes:** [Haskell_Lecture_25.pdf](../slides/Week%2010%20Lectures/Haskell_Lecture_25.pdf), [Example Graph using Inductive Approach.pdf](../slides/Week%2010%20Lectures/Example%20Graph%20using%20Inductive%20Approach.pdf), and [Example Decomposing Graph using Inductive Approach.pdf](../slides/Week%2010%20Lectures/Example%20Decomposing%20Graph%20using%20Inductive%20Approach.pdf).
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md §7.4](../SYNTAX_AND_TECHNIQUES.md#74-three-graph-representations-w9-l24-w10-l25-cycex-index-inddecomp).

---

## 2. How It Works

### Inductive Graphs: Lists Generalized to Graphs
The **Functional Graph Library (FGL)** (`Data.Graph.Inductive.Graph`) models graphs **inductively**, just like lists (`[]` and `(:)`), except insertion order is flexible and edges can connect to already-present nodes:

| List Concept | Inductive Graph Equivalent | Meaning |
|---|---|---|
| `[]` | `empty` | Empty graph |
| `(:)` (`x : xs`) | `embed` / `(&)` (`ctx & g`) | Insert node `v` together with its `Context` |
| `null xs` | `isEmpty g` | Check if graph has no nodes |
| `uncons xs` | `matchAny g` | Peel off an arbitrary node's `Context` + remaining graph |
| lookup + delete | `match v g` | Extract specific node `v`'s `Context` + remaining graph |

### Core FGL Types
```haskell
type Node        = Int
type Adj b       = [(b, Node)]              -- [(edgeLabel, neighborNode)]
type Context a b = (Adj b, Node, a, Adj b)  -- (incoming, nodeID, nodeLabel, outgoing)
type Decomp a b  = (Maybe (Context a b), Gr a b)
```
Read `(inAdj, v, label, outAdj)` carefully:
- `inAdj :: [(b, Node)]`: incoming edges **from** other nodes **to** `v` (`other -> v`).
- `v :: Node`: unique integer vertex ID.
- `label :: a`: value stored at node `v`.
- `outAdj :: [(b, Node)]`: outgoing edges **from** `v` **to** other nodes (`v -> other`).

### Building Graphs with `embed` and `(&)`
In FGL (`SimpleGraph.hs` / `GraphDecomposition.hs`):
```haskell
graph :: Gr Char String
graph = embed ([("down", 2)], 3, 'c', [("up", 1)])
      $ embed ([("right", 1)], 2, 'b', [("left", 1)])
      $ embed ([], 1, 'a', [])
      $ empty

-- Or with infix (&) (precedence 5, right-associative):
graph2 :: Gr Char String
graph2 = ([("hello", 1)], 2, 'b', []) &
         ([], 1, 'a', []) &
         empty
```
Notice how edges between `2` and `1` are attached when `2` is embedded on top of `1`: node `1`'s initial context had `([], 1, 'a', [])`, and the edges mentioning `1` live in the contexts of `2` and `3`!

### Why Structural Graph Recursion Terminates Without `visited`
When you decompose a graph with `match v g`:
```haskell
case match v g of
  (Nothing, g')              -> ... -- v not in g (already visited or absent)
  (Just (_, _, _, outs), g') -> ... -- v AND all edges touching v are removed from g'!
```
Because **`g'` strictly shrinks** (node `v` and every edge incident to `v` are removed), DFS and BFS over `Gr a b` **cannot revisit `v`**, so cycles terminate automatically via structural recursion—just like `dfsInd` in `Day13.hs`:
```haskell
dfsInd :: [Node] -> Gr a b -> [Node]
dfsInd []     _     = []
dfsInd _      Empty = []
dfsInd (v:vs) g =
  case match v g of
    (Nothing, g')             -> dfsInd vs g'
    (Just (_, _, _, out), g') -> v : dfsInd (map snd out ++ vs) g'
```
And `gmap` transforms every node context just like `map` over lists:
```haskell
gmap :: (Context a b -> Context c d) -> Gr a b -> Gr c d
```

### Key Tricks & Pitfalls
- **Standalone `Day13.hs` vs external `fgl` package:** You do **not** need to install `fgl` to run `Day13.hs`! `practise/Day13.hs` defines `data Gr a b = Empty | Context a b :& Gr a b` (`infixr 5 :&`) directly in pure Haskell.
- **Crucial `match` invariant:** In `cycleGr` (`TestDay13.hs`), node `1` is at the outside (`([], 1, 'a', []) :& ...`) while nodes `2` and `3` inside `rest` hold edges referencing `1` (`([((), 1)], 2, ...)` and `([((), 2)], 3, 'c', [((), 1)])`). Therefore, `match target` **must** collect edges referencing `target` from **both** outer contexts *and* inner `rest` contexts (and strip `target` from all remaining contexts in `g'`), flipping `in` vs `out` perspective:
  - If node `u`'s `ins` contains `(b, target)` (meaning `target -> u`), that becomes `(b, u)` in `target`'s **`outs`**!
  - If node `u`'s `outs` contains `(b, target)` (meaning `u -> target`), that becomes `(b, u)` in `target`'s **`ins`**!
- **`dfsInd` vs `bfsInd`:** The only difference is stack vs queue order in the frontier:
  - DFS prepends neighbors: `map snd out ++ vs`
  - BFS appends neighbors: `vs ++ map snd out`
- **`matchAny` in Lecture 25 vs `Example Decomposing Graph` PDF:** Lecture 25 writes `(c, g') = matchAny g` (returning `(Context a b, Gr a b)` assuming non-empty `g`), whereas `Example Decomposing Graph` uses `case match v g of (Nothing, g') -> ...; (Just ctx, g') -> ...` for safe `Maybe` decomposition.
- **`grev` (Graph Reversal):** Reversing every edge in a graph simply swaps incoming and outgoing adjacency lists in every context: `gmap (\(ins, v, lbl, outs) -> (outs, v, lbl, ins))`.

---

## 3. Practice Questions

> **Starter File:** [Day13.hs](../practise/Day13.hs) | **Run Tests:** `./tests/run_day.sh 13` (**Direct Match**)

0. **Predict Before Running:** Given `cycleGr` from `TestDay13.hs`:
   ```haskell
   cycleGr = ([], 1, 'a', [])
          :& ([((), 1)], 2, 'b', [])
          :& ([((), 2)], 3, 'c', [((), 1)])
          :& Empty
   ```
   Without opening GHCi, predict:
   - What is `match 1 cycleGr`? (Specifically, what are node `1`'s incoming and outgoing edges?)
   - What does `dfsInd [1] cycleGr` return?
   - What are `indeg 1 cycleGr` and `outdeg 1 (grev cycleGr)`?
   <details>
   <summary>Prediction Answers</summary>

   - `Just (([((), 3)], 1, 'a', [((), 2)]), ...)` — edge `3 -> 1` comes from node `3`'s `outs`, and edge `1 -> 2` comes from node `2`'s `ins`; node `1` is stripped from nodes `2` and `3` in the remaining graph.
   - `[1, 2, 3]` (after matching `1`, `1` is removed from `g'`, so when `3` pushes `1` back onto the frontier, `match 1` returns `Nothing` and stops!).
   - Both equal `1`.

   </details>

1. **Core Inductive Primitives (`Day13.hs`):** Implement `isEmpty :: Gr a b -> Bool`, `match :: Node -> Gr a b -> (Maybe (Context a b), Gr a b)`, `ufold :: (Context a b -> c -> c) -> c -> Gr a b -> c`, and `nodes :: Gr a b -> [Node]`.
2. **Traversals & Degrees (`Day13.hs`):** Implement `bfsInd :: [Node] -> Gr a b -> [Node]`, `indeg :: Node -> Gr a b -> Int`, and `outdeg :: Node -> Gr a b -> Int`.
3. **Graph Transformations (`Day13.hs`):** Implement `gmap :: (Context a b -> Context c d) -> Gr a b -> Gr c d` and `grev :: Gr a b -> Gr a b`.
4. **Reachability by Decomposition (GHCi Drill):** Using `match`, write `hasPathInd :: Node -> Node -> Gr a b -> Bool` that checks if a directed path exists from `src` to `dst` in $O(|V| + |E|)$ without any separate `visited` list.
5. **Debug the Broken Code:** This naive `match` fails on `cycleGr` in `Day13`. Explain why and fix it:
   ```haskell
   matchBroken :: Node -> Gr a b -> (Maybe (Context a b), Gr a b)
   matchBroken _ Empty = (Nothing, Empty)
   matchBroken v (c@(_, u, _, _) :& rest)
     | v == u    = (Just c, rest)
     | otherwise = let (res, r') = matchBroken v rest in (res, c :& r')
   ```
- **Edge Cases to Test:** `isEmpty Empty`; `match 99 cycleGr` (missing node); `dfsInd [99] cycleGr`; `indeg`/`outdeg` of a missing node; `grev Empty`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> :l practise/Day13.hs
> let cycleGr = ([], 1, 'a', []) :& ([((), 1)], 2, 'b', []) :& ([((), 2)], 3, 'c', [((), 1)]) :& Empty
> nodes cycleGr
[1,2,3]
> dfsInd [1] cycleGr
[1,2,3]
> bfsInd [1] cycleGr
[1,2,3]
> (indeg 1 cycleGr, outdeg 1 (grev cycleGr))
(1,1)
> fst (match 99 cycleGr)
Nothing
```

</details>

<details>
<summary>Solutions</summary>

1. **Core Primitives (`Day13.hs`):**
   ```haskell
   isEmpty :: Gr a b -> Bool
   isEmpty Empty = True
   isEmpty _     = False

   ufold :: (Context a b -> c -> c) -> c -> Gr a b -> c
   ufold _ z Empty = z
   ufold f z g@((_, v, _, _) :& _) =
     case match v g of
       (Nothing, _) -> z
       (Just c, g') -> f c (ufold f z g')

   nodes :: Gr a b -> [Node]
   nodes = ufold (\(_, v, _, _) acc -> v : acc) []

   match :: Node -> Gr a b -> (Maybe (Context a b), Gr a b)
   match target = go [] []
     where
       go _ _ Empty = (Nothing, Empty)
       go accIn accOut ((ins, u, lbl, outs) :& rest)
         | u == target =
             let (rIn, rOut, cleanRest) = harvest target rest
                 fullIn  = accIn ++ ins ++ rIn
                 fullOut = accOut ++ outs ++ rOut
             in (Just (fullIn, u, lbl, fullOut), cleanRest)
         | otherwise =
             let newOut = [(b, u) | (b, x) <- ins,  x == target]
                 newIn  = [(b, u) | (b, x) <- outs, x == target]
                 ins'   = filter ((/= target) . snd) ins
                 outs'  = filter ((/= target) . snd) outs
             in case go (accIn ++ newIn) (accOut ++ newOut) rest of
                  (Nothing, _)   -> (Nothing, (ins, u, lbl, outs) :& rest)
                  (Just ctx, r') -> (Just ctx, (ins', u, lbl, outs') :& r')

       harvest _ Empty = ([], [], Empty)
       harvest t ((ins, u, l, outs) :& rest) =
         let extraOut = [(b, u) | (b, x) <- ins,  x == t]
             extraIn  = [(b, u) | (b, x) <- outs, x == t]
             ins'     = filter ((/= t) . snd) ins
             outs'    = filter ((/= t) . snd) outs
             (rIn, rOut, rRest) = harvest t rest
         in (extraIn ++ rIn, extraOut ++ rOut, (ins', u, l, outs') :& rRest)
   ```
2. **Traversals & Degrees (`Day13.hs`):**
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
                 Just (ins, _, _, _) -> length ins

   outdeg :: Node -> Gr a b -> Int
   outdeg v g = case fst (match v g) of
                  Nothing              -> 0
                  Just (_, _, _, outs) -> length outs
   ```
3. **Transformations (`Day13.hs`):**
   ```haskell
   gmap :: (Context a b -> Context c d) -> Gr a b -> Gr c d
   gmap _ Empty    = Empty
   gmap f (c :& g) = f c :& gmap f g

   grev :: Gr a b -> Gr a b
   grev = gmap (\(ins, v, lbl, outs) -> (outs, v, lbl, ins))
   ```
4. **Reachability via Decomposition:**
   ```haskell
   hasPathInd :: Node -> Node -> Gr a b -> Bool
   hasPathInd src dst g = dst `elem` dfsInd [src] g
   ```
5. **Debug Fix:**
   `matchBroken` neither harvests edges pointing to/from `v` stored inside other nodes' contexts, nor strips dangling references to `v` from the remaining graph `g'`. Use the `go` + `harvest` implementation from Solution 1 so both `Context` edges and graph cleanup are exact.

</details>
