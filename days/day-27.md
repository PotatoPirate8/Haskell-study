[← Previous: Day 26](day-26.md) | [Index](../README.md) | [Next: Day 28 →](day-28.md)

# Day 27 — Weak-Spot Deep Repair

- **Phase:** 5 — Integration, Timed Mocks & Polishing
- **Syllabus:** Targeted remediation based on Mock Exam #1 (Days 01–26)
- **Target Time:** 2 hours

---

## 1. Reading Material

Re-read **only** the 2–3 daily guides and lecture labs corresponding to what tripped you up in [Mock Exam #1](day-26.md). Common high-impact targets:
- **Zippers:** [Day 10](day-10.md)
- **Inductive Graphs / Cyclic Graphs:** [Day 12](day-12.md)–[Day 13](day-13.md)
- **Structural Induction:** [Day 14](day-14.md)
- **Capture-Avoiding Substitution / Closures / CPS:** [Day 18](day-18.md)–[Day 19](day-19.md)
- **Monadic Parsing / `State` Monad:** [Day 22](day-22.md)–[Day 23](day-23.md)

---

## 2. How It Works — Deliberate Repair Method

Don't just re-read what went wrong—**rebuild the exact mechanism from scratch 2–3 times**:
1. **Isolate the bottleneck:** Write down the *exact* step where you froze (e.g., *"I forgot how `Parser`'s `(<*>)` threads the remaining `String`"* or *"I mixed up `LeftCrumb` when going up"*).
2. **Trace a tiny 2-node/2-token example on paper** before coding.
3. **Code it twice from a blank file** until it compiles on the first or second try with `-Wall`.

### Key Tricks for Today's Practice
- **Track A (`deleteSubtree`):** Replace focus with `Empty`, then call `goUp (Empty, bs)`—note that at the root (`bs == []`), `goUp` would return `Nothing`, so decide/handle `bs == []` explicitly (`Just (Empty, [])`).
- **Track B (`hasPathInd`):** Decompose `start` with `match start g`: if `Nothing`, return `False`; if `Just (_, _, _, out)` and `start == target`, return `True`; otherwise test `any (\u -> hasPathInd u target g') (map snd out)`. Because `g'` shrinks on every step, cycles terminate automatically!
- **Track C (`subst` & `filterCPS`):** In `(λy. λz. x y z)[x := y z]`, *both* `y` and `z` are free in `y z`, so rename `y -> y1` and `z -> z1`! In `filterCPS`, pass `ys -> k (if p x then x : ys else ys)` to the recursive call.
- **Track D (`pNest`):** Notice `NList` is mutually recursive with `pNest` via `sepBy pNest (token (char ','))` inside `[ ... ]`.
- **Track E (Proofs):** For `foldr (:) ys xs == xs ++ ys`, induct on `xs`; for `reverse (xs ++ ys) == reverse ys ++ reverse xs`, induct on `xs` and use `[] ++ zs = zs` plus `(as ++ bs) ++ cs = as ++ (bs ++ cs)`.

---

## 3. Practice Questions (Choose Your Weakest 3 Modules)

> **Starter File:** [Day27.hs](../practise/Day27.hs) | **Run Tests:** `./tests/run_day.sh 27` | **Review Log:** [ERROR_LOG.md](../ERROR_LOG.md)

### Repair Track A — Zippers & Trees
- Write a `TreeZipper` that tracks **only** `goLeft`, `goRight`, `goUp`, plus `deleteSubtree :: Zipper a -> Maybe (Zipper a)` (replaces current focus with `Empty` and moves up if possible).

### Repair Track B — Inductive Graphs & Cycles
- Implement `hasPathInd :: Node -> Node -> Gr a b -> Bool` using `match` (no explicit `visited` list!) and verify it terminates on a cycle with no path.

### Repair Track C — Capture-Avoiding Substitution & CPS
- Implement `subst` for `Term` and test the nested capture case `(λy. λz. x y z)[x := y z]`.
- Rewrite `filter :: (a -> Bool) -> [a] -> [a]` in CPS (`filterCPS`).

### Repair Track D — Monadic Parsing & `Alternative`
- Write a `Parser` for nested JSON-like integer lists `[1, [2, 3], []]` into `data Nest = NInt Int | NList [Nest]`.

### Repair Track E — Structural Induction
- Prove `foldr (:) ys xs == xs ++ ys` and `reverse (xs ++ ys) == reverse ys ++ reverse xs`.

- **Edge Cases to Test:** Deleting the root in `deleteSubtree`, cycle with no path in `hasPathInd`, nested capture `(λy. λz. x y z)[x := y z]`, and empty nested list `"[]"`.

<details>
<summary>Repair Completion Check</summary>

You are ready for Mock Exam #2 when you can write your chosen weak-spot modules from a blank file in under 15 minutes with zero `-Wall` warnings.

</details>

<details>
<summary>Solutions</summary>

### Repair Track A — Zippers & Trees
```haskell
deleteSubtree :: Zipper a -> Maybe (Zipper a)
deleteSubtree (_, []) = Just (Empty, [])
deleteSubtree (_, bs) = goUp (Empty, bs)
```

### Repair Track B — Inductive Graphs & Cycles
```haskell
hasPathInd :: Node -> Node -> Gr a b -> Bool
hasPathInd start target g = case match start g of
  (Nothing, _)              -> False
  (Just (_, _, _, out), g') ->
    start == target || any (\u -> hasPathInd u target g') (map snd out)
```

### Repair Track C — Capture-Avoiding Substitution & CPS
- **Substitution `(λy. λz. x y z)[x := y z]`:**
  - `y` is free in `y z`, so rename `λy` to `λy1`.
  - Inside `λz`, `z` is also free in `y z`, so rename `λz` to `λz1`.
  - Result: `Lam "y1" (Lam "z1" (App (App (App (Var "y") (Var "z")) (Var "y1")) (Var "z1")))`.
- **CPS `filterCPS`:**
  ```haskell
  filterCPS :: (a -> Bool) -> [a] -> ([a] -> r) -> r
  filterCPS _ []     k = k []
  filterCPS p (x:xs) k = filterCPS p xs (\ys -> k (if p x then x : ys else ys))
  ```

### Repair Track D — Monadic Parsing & `Alternative`
```haskell
data Nest = NInt Int | NList [Nest] deriving (Show, Eq)

pNest :: Parser Nest
pNest = (NInt <$> token nat)
    <|> (NList <$> (token (char '[') *> sepBy pNest (token (char ',')) <* token (char ']')))
```

### Repair Track E — Structural Induction
1. **`foldr (:) ys xs == xs ++ ys`** (induction on `xs`):
   - *Base (`xs = []`):* `foldr (:) ys [] = ys = [] ++ ys` ✓
   - *Inductive (`xs = x:xs'`):* Assume `foldr (:) ys xs' == xs' ++ ys`.
     ```text
       foldr (:) ys (x:xs')
     = x : foldr (:) ys xs'
     = x : (xs' ++ ys)        -- IH
     = (x:xs') ++ ys
     ```
2. **`reverse (xs ++ ys) == reverse ys ++ reverse xs`** (induction on `xs`, using `(++)` associativity and `zs ++ [] == zs`):
   - *Base (`xs = []`):*
     - LHS: `reverse ([] ++ ys) = reverse ys`
     - RHS: `reverse ys ++ reverse [] = reverse ys ++ [] = reverse ys` ✓
   - *Inductive (`xs = x:xs'`):* Assume `reverse (xs' ++ ys) == reverse ys ++ reverse xs'`.
     ```text
       reverse ((x:xs') ++ ys)
     = reverse (x : (xs' ++ ys))
     = reverse (xs' ++ ys) ++ [x]
     = (reverse ys ++ reverse xs') ++ [x]   -- IH
     = reverse ys ++ (reverse xs' ++ [x])   -- associativity of (++)
     = reverse ys ++ reverse (x:xs')
     ```

**Alternative Solution (Track D `pNest` via Explicit Recursive Parser, without `sepBy`):**
```haskell
pNestRec :: Parser Nest
pNestRec = (NInt <$> token nat)
       <|> (NList <$> (symbol "[" *> pElems <* symbol "]"))
  where
    pElems = (do x <- pNestRec; xs <- pRest; return (x : xs)) <|> return []
    pRest  = (do _ <- symbol ","; x <- pNestRec; xs <- pRest; return (x : xs)) <|> return []
```

</details>
