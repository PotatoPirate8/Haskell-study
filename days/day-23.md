[← Day 22](day-22.md) | [Index](../README.md) | [Day 24 →](day-24.md)

# Day 23 — Checkpoint 3: Weeks 11–12 Integration Drill

- **Phase:** 4 — Proofs, Laziness, Lambda Calculus, CEK Machine, I/O & Monoids
- **Syllabus:** Weeks 11–12 Integration (Lectures 27–33, `CEK Machine Rules.pdf`)
- **Slides & PDFs:** [Haskell_Lecture_27.pdf](../slides/Week%2011%20Lectures/Haskell_Lecture_27.pdf), [Haskell_Lecture_28.pdf](../slides/Week%2011%20Lectures/Haskell_Lecture_28.pdf), [Haskell_Lecture_29.pdf](../slides/Week%2011%20Lectures/Haskell_Lecture_29.pdf), [Haskell_Lecture_30.pdf](../slides/Week%2011%20Lectures/Haskell_Lecture_30.pdf), [CEK Machine Rules.pdf](../slides/Week%2012%20Lectures/CEK%20Machine%20Rules.pdf), [Haskell_Lecture_32.pdf](../slides/Week%2012%20Lectures/Haskell_Lecture_32.pdf), [Haskell_Lecture_33.pdf](../slides/Week%2012%20Lectures/Haskell_Lecture_33.pdf)
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) (§§4.2, 5.5, 8.2, 9.1–9.3, 10)
- **Target Time:** 90 minutes (5 timed sections × 18 minutes)

---

## 1. Reading Material

- **Integration Scope:** Review your notes from Days 17–22 and [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) §§8.2–10 before starting the timed checkpoint.
- **No new slides today:** Treat this as a closed-book mini-exam covering all Weeks 11–12 exam topics.

---

## 2. How It Works

### Weeks 11–12 Exam Synthesis Checklist
1. **Equational Reasoning & Structural Induction (Lec 27):**
   - **List induction:** Prove $P([])$, assume $P(xs)$ (IH), prove $P(x:xs)$.
   - **Tree induction:** Prove $P(\text{Leaf } a)$ (or $P(\text{Empty})$), assume $P(l)$ and $P(r)$, prove $P(\text{Node } x\; l\; r)$.
   - **Function extensionality:** $\forall x.\; f\; x = g\; x \implies f = g$.
2. **Evaluation Strategies & Strictness (Lec 28–29):**
   - **No reduction under $\lambda$:** `\x -> e` is already a terminated WHNF value (thunk).
   - **CBV** (leftmost innermost) vs **CBN** (leftmost outermost) vs **Lazy Evaluation** (`CBN + Graph Reduction`).
   - Fix tail-recursion thunk buildup with `($!)`: `(go $! (acc + x)) xs`.
3. **Untyped Lambda Calculus & CEK Machine R1–R5 (Lec 30 + CEK PDF):**
   - Left-associative application `e1 e2 e3 = (e1 e2) e3`; right-extending bodies `\x -> \y -> e = \x -> (\y -> e)`.
   - $\alpha$-conversion prevents capture when renaming binders; $\beta$-reduction substitutes **free** occurrences only.
   - CEK state `(C | E | K)` with rules **R1** (lookup & switch to `E2`), **R2** (push `[-] e2 E`), **R3** (`λ -> cl`), **R4** (`W | E1 | [-] e E2 : K -> e | E2 | W [-] : K` CBV arg eval), **R5** (`W | E1 | cl(λ x -> e, E2) [-] : K -> e | update E2 x W | K`).
4. **Functional I/O & Monoids / `Data.Ix` (Lec 32–33):**
   - `<-` executes `IO`, `let` binds pure values, `return` wraps without exiting.
   - `when`, `mapM_`, `forM`, `forever`.
   - `newtype` (1 constructor, 1 field), `Monoid` (`mempty`, `<>`, `mconcat`, 3 laws), `Sum`/`Product`/`Any`/`All`/`Ordering`/`Maybe`, and `Data.Ix` (`range`, `index`, `inRange`, `rangeSize`).

### Key Tricks for Today's Practice
- **Read-only paper trace before GHCi:** On paper, write every CEK step with explicit `(C | E | K)` bars so you never drop a continuation frame or switch environments prematurely.
- **Avoid double-counting `inRange` in `Data.Ix`:** Always check `inRange bounds ix` before calling `index bounds ix`.
- **Log every friction point:** After grading yourself against the solutions, record any mistake costing > 3 minutes in [ERROR_LOG.md](../ERROR_LOG.md) so [Day 27](day-27.md) targets it.

---

## 3. Practice Questions

> **Self-Contained Checkpoint Drill** *(Timed 90-minute closed-book check; 5 tasks × 20 marks = 100.)*
>
> [!WARNING]
> **`practise/Day23.hs` and `tests/TestDay23.hs` are OUT OF SCOPE:** They cover the legacy *State Monad*, which is **not** in COMP2312 Weeks 1–12. Write your solutions in a fresh `/tmp/Checkpoint3.hs` and on paper for the proof and CEK trace.

0. **Predict Before Running:** Without running GHCi, answer:
   - In `\x -> (2 + 3) * x`, how many redexes are reduced before the lambda is applied?
   - Given `inf = 1 + inf`, what happens to `(\x -> 42) inf` under CBV vs CBN?
   - What does `getAll (mconcat [All True, All True]) <> getAll mempty` fail with (type error)?
   - What is the final closure produced by `((\x -> (\y -> x)) (\z -> z)) (\w -> w)`?
   <details>
   <summary>Prediction Answers</summary>

   - **0** redexes—Haskell does **not** reduce under a $\lambda$.
   - Under **CBV**, diverges (tries to reduce `inf` first); under **CBN**, terminates with `42`.
   - **Type error!** `getAll ...` returns `Bool`, and `Bool` has no `Monoid`/`Semigroup` instance (`(<>)` needs `All`, not `Bool`).
   - `cl(\z -> z, [])`.

   </details>

1. **Task 1 — Structural Induction Proof `[20]`:**
   Given:
   ```haskell
   data Tree a = Empty | Node a (Tree a) (Tree a)

   size :: Tree a -> Int
   size Empty        = 0
   size (Node _ l r) = 1 + size l + size r

   mirror :: Tree a -> Tree a
   mirror Empty        = Empty
   mirror (Node x l r) = Node x (mirror r) (mirror l)

   inorder :: Tree a -> [a]
   inorder Empty        = []
   inorder (Node x l r) = inorder l ++ [x] ++ inorder r
   ```
   Using structural induction and equational reasoning:
   - **(a)** Prove `size (mirror t) = size t` for all finite trees `t`.
   - **(b)** Prove `inorder (mirror t) = reverse (inorder t)` for all finite trees `t` (you may cite `reverse (xs ++ ys) = reverse ys ++ reverse xs` and associativity of `(++)`).

2. **Task 2 — Evaluation Strategies, Thunks & `($!)` `[20]`:**
   - **(a)** Trace `(\x -> x + x) (2 * 3)` step by step under **CBN** (counting multiplications) vs **Lazy Evaluation** (sharing).
   - **(b)** Write a space-efficient tail-recursive `prodStrict :: [Int] -> Int` using `($!)` so no thunk chain builds on the heap, and explain how `:sprint` in GHCi demonstrates that `let xs = map (+1) [1,2,3 :: Int]` starts unevaluated (`_`).

3. **Task 3 — $\alpha$/$\beta$-Reduction & CEK Machine R1–R5 Trace `[20]`:**
   - **(a)** Reduce `((\x -> \y -> x y) (\y -> y)) z` showing explicit $\alpha$-renaming if any capture risk arises.
   - **(b)** Write the **complete** step-by-step CEK machine trace `(C | E | K)` using rules **R1–R5** starting from:
     `(((\x -> \y -> y) (\a -> a)) (\b -> b)) | [] | []`

4. **Task 4 — Functional I/O Script `[20]`:**
   Write `lineLogger :: IO ()` using `do`, `<-`, `let`, `when`, and `mapM_`:
   - Loop reading lines with `getLine` until the user enters `""` (empty line) or `"DONE"`.
   - Use `when` to print `"[empty ignored]"` if the line contains only spaces (`all (== ' ') line && not (null line)`).
   - Collect all non-blank entered lines and, upon finishing, print `"Total lines: <n>"` followed by each line in uppercase prefixed with `"> "` using `mapM_`.

5. **Task 5 — `newtype`, `Monoid` & `Data.Ix` `[20]`:**
   - Define `newtype Score = Score { getScore :: Int } deriving (Eq, Ord, Show)` with `Semigroup`/`Monoid` using `(+)` and `0`.
   - Given `type Cell = (Int, Int)` and bounds `b = ((0, 0), (2, 2))`, write `scoreGrid :: (Cell, Cell) -> [(Cell, Maybe Score)] -> (Int, Int)` that filters out out-of-bounds coordinates via `inRange`, sums valid `Just` scores using `mconcat`, and returns `(validCellCount, totalScore)`.

6. **Debug the Error:** Find and fix all 4 Weeks 11–12 bugs in this snippet:
   ```haskell
   import Control.Monad (when)
   import Data.Monoid
   import Data.Ix (index)

   -- Bug 1: naive capture-unsafe substitution
   subst :: String -> String -> String -> String
   subst = undefined -- see Expr version below:

   data LExpr = Var String | Lam String LExpr | App LExpr LExpr deriving (Show, Eq)
   badSubst :: LExpr -> String -> LExpr -> LExpr
   badSubst (Var x)     y e | x == y = e | otherwise = Var x
   badSubst (Lam x b)   y e = Lam x (badSubst b y e)
   badSubst (App a b)   y e = App (badSubst a y e) (badSubst b y e)

   -- Bug 2: lazy accumulator leak
   sumLeak :: Int -> [Int] -> Int
   sumLeak acc []     = acc
   sumLeak acc (x:xs) = sumLeak (acc + x) xs

   -- Bug 3: broken IO
   askName :: IO ()
   askName = do
     let n = getLine
     when (null n) return ()
     putStrLn n

   -- Bug 4: Monoid & Ix mix-up
   badGrid = index ((0,0),(2,2 :: Int)) (3,1)
   ```

- **Edge Cases to Test:**
  - `size (mirror Empty) == 0`; `inorder (mirror (Node 1 (Node 2 Empty Empty) Empty)) == [1, 2]`.
  - `prodStrict [] == 1` and `prodStrict [2, 0, 5] == 0`.
  - `scoreGrid ((0,0),(2,2)) [((3,3), Just (Score 10)), ((1,1), Nothing), ((0,2), Just (Score 7))]` returns `(2, 7)`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
:set -Wall
> prodStrict [1..5]
120
> scoreGrid ((0,0),(2,2)) [((3,3), Just (Score 10)), ((1,1), Nothing), ((0,2), Just (Score 7))]
(2,7)
> let xs = map (+1) [1,2,3 :: Int]
> :sprint xs
xs = _
> head xs
2
> :sprint xs
xs = 2 : _
```

</details>

<details>
<summary>Solutions</summary>

1. **Task 1 — Structural Induction Proofs:**
   - **(a) `size (mirror t) = size t`:**
     - *Base Case (`t = Empty`):* `size (mirror Empty) = size Empty`.
     - *Inductive Hypothesis:* Assume `size (mirror l) = size l` and `size (mirror r) = size r`.
     - *Inductive Step (`t = Node x l r`):*
       ```text
       size (mirror (Node x l r))
         = size (Node x (mirror r) (mirror l))       [def. mirror]
         = 1 + size (mirror r) + size (mirror l)     [def. size]
         = 1 + size r + size l                       [by IH]
         = 1 + size l + size r                       [commutativity of +]
         = size (Node x l r)                         [def. size]
       ```
     - *Conclusion:* Holds for all finite `Tree a`.
   - **(b) `inorder (mirror t) = reverse (inorder t)`:**
     - *Base Case (`t = Empty`):* `inorder (mirror Empty) = inorder Empty = [] = reverse [] = reverse (inorder Empty)`.
     - *Inductive Hypothesis:* Assume `inorder (mirror l) = reverse (inorder l)` and `inorder (mirror r) = reverse (inorder r)`.
     - *Inductive Step (`t = Node x l r`):*
       ```text
       inorder (mirror (Node x l r))
         = inorder (Node x (mirror r) (mirror l))                 [def. mirror]
         = inorder (mirror r) ++ [x] ++ inorder (mirror l)        [def. inorder]
         = reverse (inorder r) ++ [x] ++ reverse (inorder l)      [by IH]
         = reverse (inorder r) ++ reverse [x] ++ reverse (inorder l) [reverse [x] = [x]]
         = reverse ([x] ++ inorder r) ++ reverse (inorder l)      [reverse distr. over ++]
         = reverse (inorder l ++ [x] ++ inorder r)                [reverse distr. + ++ assoc.]
         = reverse (inorder (Node x l r))                         [def. inorder]
       ```

2. **Task 2 — Evaluation Strategies & `($!)`:**
   - **(a)**
     - *CBN:* `(\x -> x + x) (2 * 3)` $\to$ `(2 * 3) + (2 * 3)` $\to$ `6 + (2 * 3)` $\to$ `6 + 6` $\to$ `12` (**2** multiplications).
     - *Lazy:* `(\x -> x + x) (2 * 3)` $\to$ `p + p` where `p = 2 * 3`; forcing left `p` evaluates `2 * 3` to `6` once and overwrites `p`, so right `p` reads `6` directly $\to$ `6 + 6 = 12` (**1** multiplication).
   - **(b)**
     ```haskell
     prodStrict :: [Int] -> Int
     prodStrict = go 1
       where
         go acc []     = acc
         go acc (x:xs) = (go $! (acc * x)) xs
     ```
     In GHCi, `let xs = map (+1) [1,2,3 :: Int]` shows `xs = _` under `:sprint xs` because `map` hasn't been forced yet; after `head xs`, `:sprint xs` shows `2 : _` (only the first element forced).

3. **Task 3 — Lambda Reduction & CEK Trace:**
   - **(a)** In `((\x -> \y -> x y) (\y -> y)) z`, reducing the outer redex substitutes `x := \y -> y` inside `\y -> x y`. Here `\y -> y` has **no free variables** (it is closed!), so no variable capture occurs:
     `((\x -> \y -> x y) (\y -> y)) z  ->  (\y -> (\y -> y) y) z  ->  (\y -> y) z  ->  z`.
     *(Note: If the argument had been `\w -> y` with `y` free, we would first $\alpha$-rename `\y -> x y` to `\v -> x v`.)*
   - **(b) Complete CEK Trace (`(((\x -> \y -> y) (\a -> a)) (\b -> b)) | [] | []`):**
     ```text
        ((\x -> \y -> y) (\a -> a)) (\b -> b) | [] | []
     -> (R2) (\x -> \y -> y) (\a -> a) | [] | ([-] (\b -> b) []) : []
     -> (R2) \x -> \y -> y | [] | ([-] (\a -> a) []) : ([-] (\b -> b) []) : []
     -> (R3) cl(\x -> \y -> y, []) | [] | ([-] (\a -> a) []) : ([-] (\b -> b) []) : []
     -> (R4) \a -> a | [] | (cl(\x -> \y -> y, []) [-]) : ([-] (\b -> b) []) : []
     -> (R3) cl(\a -> a, []) | [] | (cl(\x -> \y -> y, []) [-]) : ([-] (\b -> b) []) : []
     -> (R5) \y -> y | [x -> cl(\a -> a, [])] | ([-] (\b -> b) []) : []
     -> (R3) cl(\y -> y, [x -> cl(\a -> a, [])]) | [x -> cl(\a -> a, [])] | ([-] (\b -> b) []) : []
     -> (R4) \b -> b | [] | (cl(\y -> y, [x -> cl(\a -> a, [])]) [-]) : []
     -> (R3) cl(\b -> b, []) | [] | (cl(\y -> y, [x -> cl(\a -> a, [])]) [-]) : []
     -> (R5) y | [y -> cl(\b -> b, []), x -> cl(\a -> a, [])] | []
     -> (R1) \b -> b | [] | []
     -> (R3) cl(\b -> b, []) | [] | []
     ```

4. **Task 4 — `lineLogger`:**
   ```haskell
   import Control.Monad (when)
   import Data.Char (toUpper)

   lineLogger :: IO ()
   lineLogger = go []
     where
       go acc = do
         line <- getLine
         if null line || line == "DONE"
           then do
             let collected = reverse acc
             putStrLn $ "Total lines: " ++ show (length collected)
             mapM_ (\s -> putStrLn ("> " ++ map toUpper s)) collected
           else if all (== ' ') line
             then do
               when True $ putStrLn "[empty ignored]"
               go acc
             else go (line : acc)
   ```

5. **Task 5 — `Score` & `scoreGrid`:**
   ```haskell
   import Data.Ix (Ix(..))

   newtype Score = Score { getScore :: Int } deriving (Eq, Ord, Show)

   instance Semigroup Score where
     Score a <> Score b = Score (a + b)

   instance Monoid Score where
     mempty = Score 0

   type Cell = (Int, Int)

   scoreGrid :: (Cell, Cell) -> [(Cell, Maybe Score)] -> (Int, Int)
   scoreGrid bounds entries =
     let valid = [ms | (c, ms) <- entries, inRange bounds c]
         total = maybe 0 getScore (mconcat valid)
     in (length valid, total)
   ```

6. **Debug the Error (Fixed):**
   - Bug 1: `badSubst (Lam x b) y e` must **stop** if `x == y` (bound variable shadowing) and must **$\alpha$-rename `x`** if `x` appears in `freeVars e` (capture avoidance).
   - Bug 2: `(sumLeak $! (acc + x)) xs` avoids thunk buildup.
   - Bug 3: Use `n <- getLine`, and `when (null n) (return ())` (note: `when (null n) $ putStrLn "Empty"` is actually what prints/acts, since `when ... (return ())` wouldn't exit!).
   - Bug 4: `(3, 1)` is out of `((0,0),(2,2))` bounds! Guard with `inRange` first.

</details>
