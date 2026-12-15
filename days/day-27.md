[← Day 26](day-26.md) | [Index](../README.md) | [Day 28 →](day-28.md)

# Day 27 — Weak-Spot Deep Repair (Graphs, Zippers, Induction & CEK Traces)

- **Phase:** 5 — Sample Paper Walkthroughs, Timed Mocks & Exam Polishing
- **Syllabus:** Targeted Repair via [ERROR_LOG.md](../ERROR_LOG.md) & Weeks 8–12 High-Friction Topics
- **Slides & PDFs:** [Haskell_Lecture_23.pdf](../slides/Week%208%20Lectures/Haskell_Lecture_23.pdf), [Haskell_Lecture_24.pdf](../slides/Week%209%20Lectures/Haskell_Lecture_24.pdf), [Haskell_Lecture_25.pdf](../slides/Week%2010%20Lectures/Haskell_Lecture_25.pdf), [Haskell_Lecture_27.pdf](../slides/Week%2011%20Lectures/Haskell_Lecture_27.pdf), [Haskell_Lecture_30.pdf](../slides/Week%2011%20Lectures/Haskell_Lecture_30.pdf), [CEK Machine Rules.pdf](../slides/Week%2012%20Lectures/CEK%20Machine%20Rules.pdf)
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) (§§7.3–9.3)
- **Target Time:** 1.5–2 hours

---

## 1. Reading Material

- **Your Error Log:** Open [ERROR_LOG.md](../ERROR_LOG.md) first and identify the **top 2–3 slowest or lowest-scoring topics** from Checkpoints 1–3 and Mock Exam #1.
- **Targeted Re-Reads (Pick Only What You Missed):**
  - Zippers: [Haskell_Lecture_23.pdf](../slides/Week%208%20Lectures/Haskell_Lecture_23.pdf)
  - Indexed & Cyclic Graphs: [Haskell_Lecture_24.pdf](../slides/Week%209%20Lectures/Haskell_Lecture_24.pdf)
  - Inductive Graphs (FGL): [Haskell_Lecture_25.pdf](../slides/Week%2010%20Lectures/Haskell_Lecture_25.pdf), [Example Decomposing Graph using Inductive Approach.pdf](../slides/Week%2010%20Lectures/Example%20Decomposing%20Graph%20using%20Inductive%20Approach.pdf)
  - Induction, Lambda Substitution & CEK Machine: [Haskell_Lecture_27.pdf](../slides/Week%2011%20Lectures/Haskell_Lecture_27.pdf), [Haskell_Lecture_30.pdf](../slides/Week%2011%20Lectures/Haskell_Lecture_30.pdf), [CEK Machine Rules.pdf](../slides/Week%2012%20Lectures/CEK%20Machine%20Rules.pdf)

---

## 2. How It Works

### Five Highest-Friction Exam Traps & How to Eliminate Them
1. **Zipper `goUp` & `deleteSubtree`:**
   - `LeftCrumb x r` means *"we went **left**, leaving parent `x` and right sibling `r` behind"* $\implies$ `goUp` rebuilds `Node x t r` (focus `t` on the **left**).
   - `deleteSubtree` replaces the *current focus* with `Empty` and moves up one step (or returns `Nothing` if already at root `[]`!).
2. **Inductive FGL `match v g` (Order-Independent Graph Decomposition):**
   - Nodes in `c1 :& c2 :& GEmpty` can store edges referencing `v` in **later** contexts as well as earlier ones!
   - When `v == n` matches a context `(inc, n, lbl, out) :& g`, `match` must **both** collect any incoming/outgoing edges touching `v` from `g` **and** strip all references to `v` out of `g` so recursive graph traversals (`hasPathInd`) never revisit `v` or follow stale edges.
3. **Capture-Avoiding Lambda Substitution `subst x s term`:**
   - Naive `subst` breaks on **shadowing** (`(\x -> x)[x := s]` must NOT substitute inside `Lam x ...`) and **variable capture** (`(\y -> x y)[x := y z]` must $\alpha$-rename `y` to a fresh name `y1` not free in `s` or `body`!).
4. **`Data.Graph` / Cyclic `0..500` Edge Cases:**
   - Remember `n < 500` excludes `500 -> 501`, and `0 -> 1 -> 0` cycles require `visited` tracking.
5. **CEK Machine R1 vs R4 vs R5 Environment Switching:**
   - **R1** switches to the closure's captured `E2` (lexical scope).
   - **R4** switches to the frame's saved `E2` to evaluate the argument (**CBV**).
   - **R5** extends the **closure's** `E2` (`update E2 x W`), **not** `E1`!

### Key Tricks for Today's Practice
- **Verify `subst` on nested binders:** Always test `subst "x" (App (Var "y") (Var "z")) (Lam "y" (Lam "z" (App (App (Var "x") (Var "y")) (Var "z"))))` so you confirm *both* `y` and `z` rename to `y1`, `z1` cleanly.
- **Verify `hasPathInd` on cycles:** Test both reachable paths (`1 -> 2 -> 3` and `3 -> 1 -> 2`) and unreachable targets (`1 -> 99`) to prove decomposition terminates on cycles.

---

## 3. Practice Questions

> **Starter File:** [Day27.hs](../practise/Day27.hs) — complete **Tracks A–C only** and verify them directly in GHCi!
>
> [!IMPORTANT]
> **Skip Track D (`Parser` / `pNest`) in `Day27.hs`:** `Parser` is out of scope for COMP2312 Weeks 1–12. Because `./tests/run_day.sh 27` checks `pNest`, test Tracks A–C directly in GHCi (`:l practise/Day27.hs`) using the verification checks below.

0. **Predict Before Running:** Without running GHCi, predict:
   - `deleteSubtree (Node 2 Empty Empty, [LeftCrumb 1 (Node 3 Empty Empty)])`
   - In `cycGr = ([], 1, 'a', []) :& ([((), 1)], 2, 'b', []) :& ([((), 2)], 3, 'c', [((), 1)]) :& GEmpty`, what are the `inc` and `out` lists of `match 1 cycGr`?
   - What does `subst "x" (Var "y") (Lam "x" (Var "x"))` return?
   <details>
   <summary>Prediction Answers</summary>

   - `Just (Node 1 Empty (Node 3 Empty Empty), [])`.
   - `inc = [((), 3)]` (from node 3's `out`), `out = [((), 2)]` (from node 2's `inc`).
   - `Lam "x" (Var "x")` (unchanged—inner `x` is bound!).

   </details>

1. **Track A — Zipper Repair ([Day27.hs](../practise/Day27.hs)):** Implement `goLeft`, `goRight`, `goUp`, and `deleteSubtree :: Zipper a -> Maybe (Zipper a)` (replaces current focus with `Empty` and moves up into parent; returns `Nothing` at root `[]`).

2. **Track B — Inductive FGL Graph Repair ([Day27.hs](../practise/Day27.hs)):** Implement `match :: Node -> Gr a b -> (Maybe (Context a b), Gr a b)` (collecting edges from remaining contexts and stripping `v` completely) and `hasPathInd :: Node -> Node -> Gr a b -> Bool` using `match`.

3. **Track C — Capture-Avoiding Substitution & CPS ([Day27.hs](../practise/Day27.hs)):** Implement `subst :: Name -> Term -> Term -> Term` using `freeVars` and `freshName` (`base ++ "1"`, `"2"`, ...) plus `filterCPS :: (a -> Bool) -> [a] -> ([a] -> r) -> r`.

4. **Targeted `ERROR_LOG.md` Re-Drill (Induction & CEK):**
   - **Induction:** Prove by structural induction on `Tree a` (`Empty | Node a (Tree a) (Tree a)`) that `sumTree (fmap (+1) t) = sumTree t + sizeTree t`.
   - **CEK Trace:** Re-trace `((\x -> \y -> x) (\z -> z)) (\w -> w)` if your Mock #1 CEK trace had any wrong rule or wrong environment; otherwise trace `((\x -> x) (\y -> y)) (\z -> z)`.

5. **Debug the Error:** Fix the subtle bug in this broken `match` implementation (when matching a node at the head of `:&`):
   ```haskell
   badMatch :: Node -> Gr a b -> (Maybe (Context a b), Gr a b)
   badMatch _ GEmpty = (Nothing, GEmpty)
   badMatch v ((inc, n, lbl, out) :& g)
     | v == n    = (Just (inc, n, lbl, out), g)  -- Bug! Leaves edges to/from v in g AND misses edges stored in g!
     | otherwise =
         let (res, g') = badMatch v g
         in (res, (inc, n, lbl, out) :& g')
   ```

- **Edge Cases to Test:**
  - `deleteSubtree (Node 1 Empty Empty, []) == Nothing`.
  - `match 99 cycGr == (Nothing, cycGr)`.
  - `hasPathInd 1 1 cycGr == True` and `hasPathInd 3 2 cycGr == True` (follows `3 -> 1 -> 2` across the cycle).
  - `subst` on shadowing (`Lam "x" (Var "x")`) AND nested capture (`Lam "y" (Lam "z" (App (App (Var "x") (Var "y")) (Var "z")))`).

<details>
<summary>GHCi Verification Checks</summary>

```ghci
:l practise/Day27.hs
> deleteSubtree (Node (2 :: Int) Empty Empty, [LeftCrumb 1 Empty])
Just (Node 1 Empty Empty,[])
> let cycGr = ([], 1, 'a', []) :& ([((), 1)], 2, 'b', []) :& ([((), 2)], 3, 'c', [((), 1)]) :& GEmpty :: Gr Char ()
> hasPathInd 1 3 cycGr
True
> hasPathInd 1 99 cycGr
False
> subst "x" (App (Var "y") (Var "z")) (Lam "y" (Lam "z" (App (App (Var "x") (Var "y")) (Var "z"))))
Lam "y1" (Lam "z1" (App (App (App (Var "y") (Var "z")) (Var "y1")) (Var "z1")))
> filterCPS even [1..6 :: Int] id
[2,4,6]
```

</details>

<details>
<summary>Solutions</summary>

1. **Track A (`Zipper`):**
   ```haskell
   goLeft, goRight, goUp :: Zipper a -> Maybe (Zipper a)
   goLeft  (Node x l r, cs) = Just (l, LeftCrumb x r : cs)
   goLeft  (Empty, _)       = Nothing
   goRight (Node x l r, cs) = Just (r, RightCrumb x l : cs)
   goRight (Empty, _)       = Nothing
   goUp    (t, LeftCrumb x r : cs)  = Just (Node x t r, cs)
   goUp    (t, RightCrumb x l : cs) = Just (Node x l t, cs)
   goUp    (_, [])                  = Nothing

   deleteSubtree :: Zipper a -> Maybe (Zipper a)
   deleteSubtree (_, LeftCrumb x r : cs)  = Just (Node x Empty r, cs)
   deleteSubtree (_, RightCrumb x l : cs) = Just (Node x l Empty, cs)
   deleteSubtree (_, [])                  = Nothing
   ```

2. **Track B (`Gr` `match` & `hasPathInd`):**
   ```haskell
   match :: Node -> Gr a b -> (Maybe (Context a b), Gr a b)
   match _ GEmpty = (Nothing, GEmpty)
   match v ((inc, n, lbl, out) :& g)
     | v == n =
         let (extraInc, extraOut, g') = collectAndStrip v g
             inc' = filter ((/= v) . snd) inc ++ extraInc
             out' = filter ((/= v) . snd) out ++ extraOut
         in (Just (inc', n, lbl, out'), g')
     | otherwise =
         case match v g of
           (Nothing, g') -> (Nothing, (inc, n, lbl, out) :& g')
           (Just (ci, cn, cl, co), g') ->
             let fromOut = [(e, n) | (e, dst) <- out, dst == v]
                 fromInc = [(e, n) | (e, src) <- inc, src == v]
                 inc'    = filter ((/= v) . snd) inc
                 out'    = filter ((/= v) . snd) out
             in (Just (ci ++ fromOut, cn, cl, co ++ fromInc), (inc', n, lbl, out') :& g')
     where
       collectAndStrip _ GEmpty = ([], [], GEmpty)
       collectAndStrip target ((i, m, l, o) :& rest) =
         let (ei, eo, rest') = collectAndStrip target rest
             fromO = [(e, m) | (e, dst) <- o, dst == target]
             fromI = [(e, m) | (e, src) <- i, src == target]
             i'    = filter ((/= target) . snd) i
             o'    = filter ((/= target) . snd) o
         in (fromO ++ ei, fromI ++ eo, (i', m, l, o') :& rest')

   hasPathInd :: Node -> Node -> Gr a b -> Bool
   hasPathInd start goal g = go [start] g
     where
       go [] _ = False
       go (u:q) gr
         | u == goal = True
         | otherwise = case match u gr of
             (Nothing, gr')             -> go q gr'
             (Just (_, _, _, out), gr') -> go (q ++ map snd out) gr'
   ```

3. **Track C (`subst` & `filterCPS`):**
   ```haskell
   import Data.List (nub)

   freeVars :: Term -> [Name]
   freeVars (Var x)     = [x]
   freeVars (Lam x t)   = filter (/= x) (freeVars t)
   freeVars (App t1 t2) = nub (freeVars t1 ++ freeVars t2)

   freshName :: [Name] -> Name -> Name
   freshName avoid base =
     head [cand | n <- [(1 :: Int)..], let cand = base ++ show n, cand `notElem` avoid]

   subst :: Name -> Term -> Term -> Term
   subst x s (Var y)
     | y == x    = s
     | otherwise = Var y
   subst x s (App t1 t2) = App (subst x s t1) (subst x s t2)
   subst x s (Lam y body)
     | y == x = Lam y body
     | y `elem` freeVars s =
         let avoid = freeVars s ++ freeVars body ++ [x, y]
             y'    = freshName avoid y
             body' = subst y (Var y') body
         in Lam y' (subst x s body')
     | otherwise = Lam y (subst x s body)

   filterCPS :: (a -> Bool) -> [a] -> ([a] -> r) -> r
   filterCPS _ []     k = k []
   filterCPS p (x:xs) k = filterCPS p xs (\ys -> if p x then k (x:ys) else k ys)
   ```

4. **Induction Proof & CEK Trace:**
   - *Induction (`sumTree (fmap (+1) t) = sumTree t + sizeTree t`):*
     - Base (`Empty`): `0 = 0 + 0`.
     - Step (`Node x l r`): `sumTree (Node (x+1) (fmap (+1) l) (fmap (+1) r)) = (x + 1) + (sumTree l + sizeTree l) + (sumTree r + sizeTree r) = (x + sumTree l + sumTree r) + (1 + sizeTree l + sizeTree r) = sumTree (Node x l r) + sizeTree (Node x l r)`.
   - *CEK (`((\x -> x) (\y -> y)) (\z -> z) | [] | []`):*
     `R2` $\to$ `R2` $\to$ `R3` (`cl(\x->x,[])`) $\to$ `R4` $\to$ `R3` (`cl(\y->y,[])`) $\to$ `R5` (`x | [x->cl(\y->y,[])] | ([-] (\z->z) []):[]`) $\to$ `R1` (`\y->y | [] | ([-] (\z->z) []):[]`) $\to$ `R3` $\to$ `R4` $\to$ `R3` (`cl(\z->z,[])`) $\to$ `R5` (`y | [y->cl(\z->z,[])] | []`) $\to$ `R1` (`\z->z | [] | []`) $\to$ `R3` (`cl(\z->z,[]) | [] | []`).

5. **Debug the Error:** `badMatch` missed both halves of graph decomposition: when `v == n`, it must collect edges touching `v` from `g` and strip `v` from `g`; in `otherwise`, it must move edges referencing `v` into `res` and strip `v` from `(inc, n, lbl, out)` (as implemented in Solution 2 above).

</details>
