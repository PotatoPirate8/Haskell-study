[← Day 29](day-29.md) | [Index](../README.md)

# Day 30 — Light Review & Exam-Day Readiness

- **Phase:** 5 — Sample Paper Walkthroughs, Timed Mocks & Exam Polishing
- **Syllabus:** Full COMP2312 Weeks 1–12 Consolidation
- **Slides & PDFs:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md), [ERROR_LOG.md](../ERROR_LOG.md), [Sample Question Paper.pdf](../slides/Sample%20Question%20Paper/Sample%20Question%20Paper.pdf)
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md)
- **Target Time:** 45–60 minutes (light review only—no heavy coding or timed mocks!)

---

## 1. Reading Material

- **Quick Scan Only:** Skim [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) once from top to bottom and review your resolved rows in [ERROR_LOG.md](../ERROR_LOG.md).
- **Rest Rule:** Stop all heavy coding today. Sleep and mental clarity are worth more than cramming new material.

---

## 2. How It Works

### The 10 High-Yield Mental Anchors for Exam Day
1. **Operator Precedence & Negative Literals:**
   Function application (`10`) binds tightest, then `(.)` / `(!!)` / `(!)` (`9`), `^` (`8`), `* /` (`7`), `+ -` / `<>` (`6`), `:` / `++` / `&` (`5`), `== / < / <$> / <*>` (`4`), `&&` (`3`), `||` (`2`), `>>` (`1`), `$` / `$!` (`0`). Always parenthesize negative args (`f (-3)`).
2. **`foldr` vs `foldl`:**
   `foldr :: (a -> b -> b) -> b -> [a] -> b` replaces `(:)` and `[]` and works lazily on infinite lists; `foldl :: (b -> a -> b) -> b -> [a] -> b` threads an accumulator left-to-right (use `($!)` or `foldl'` to prevent thunk buildup).
3. **`Functor`, `Applicative` & `Monoid` Laws:**
   - `Functor` (`* -> *`): `fmap id == id`, `fmap (f . g) == fmap f . fmap g`.
   - `Applicative` (`* -> *`): `f <$> x <*> y` (`[]` = Cartesian product, `ZipList` = pairwise, `Maybe` = short-circuit, `IO` = sequence).
   - `Monoid` (`*`): `mempty <> x == x`, `x <> mempty == x`, `(x <> y) <> z == x <> (y <> z)` (`Sum`, `Product`, `Any`, `All`, `Ordering`, `Maybe`, `[a]`).
4. **Zippers:**
   `data Direction a = L a (Tree a) | R a (Tree a)` stores the parent value and **unvisited sibling**. `goUp` reconstructs `Node x t r` for `L x r` and `Node x l t` for `R x l`.
5. **Three Graph Representations:**
   - **Indexed (`Data.Graph`/`Data.Array`):** `buildG (0, 500) edges`, `reachable`, `(!)`.
   - **Cyclic ("Tying the Knot"):** Lazy self-referential nodes (`nodes !! target`); **must** track `visited` to terminate on cycles.
   - **Inductive (FGL):** `Context a b = (Adj b, Node, a, Adj b)`, `empty`, `(&)`/`embed`, `match` removes matched node + incident edges so recursion terminates.
6. **Structural Induction (4 Steps):**
   Base case(s) (`[]` / `Leaf` / `Empty`) $\to$ Inductive Hypothesis $\to$ Inductive Step (equational reasoning) $\to$ Conclusion (+ **Function Extensionality** for `f = g`).
7. **Evaluation Strategies & Strictness:**
   No reduction under $\lambda$. **CBV** = leftmost innermost; **CBN** = leftmost outermost; **Lazy** = CBN + graph reduction (sharing); `($!)` forces WHNF.
8. **Untyped Lambda Calculus:**
   Application left-associative; $\lambda$ extends right. $\alpha$-conversion renames bound variables to prevent capture; $\beta$-reduction substitutes **free** occurrences only.
9. **CEK Machine Rules R1–R5 (`C | E | K`):**
   **R1** lookup `cl(λ x -> e, E2)` & switch to `E2`; **R2** push `[-] e2 E`; **R3** close `λ` into `cl`; **R4** switch to arg `e` in `E2` with `W [-]`; **R5** apply closure with `update E2 x W`.
10. **Functional I/O & Sample Q1–Q10 Checklist:**
    `<-` executes `IO`, `let` binds pure values, `return` wraps without exiting; `when`, `mapM_`, `forM`, `forever`. Keep `n < 500` and cycle-safe `visited` sharp for graph questions!

### Exam-Day Execution & Logistics Checklist
- [ ] Launch editor (VS Code / Notepad++) and GHCi immediately; run `:set -Wall` in GHCi.
- [ ] Read all 10 questions first (~5 mins); knock out your fastest questions (e.g. `reverseCount`, `euclid`, `altMap`, `quicksort`) in the first 30 minutes to bank marks and calm nerves.
- [ ] Write explicit type signatures and base/boundary guards (`<= 0`, `[]`, `Empty`, `0..500` bounds).
- [ ] For **every** question, save **both** the clean `.hs` code and the verbatim GHCi test transcript into your single `.docx` / `.txt` file, clearly numbered `Q1`–`Q10`.
- [ ] Leave 10 minutes at the end to verify numbering, check no question was skipped, and back up your submission file before uploading to Blackboard.

---

## 3. Practice Questions

> **5-Minute GHCi Warm-Up Only** *(No heavy exercises or timed mocks today!)*

0. **Predict Before Running (Final Mental Check):**
   - What is `getSum (mconcat [Sum 2, mempty, Sum 5])`?
   - What does `fst (1, error "boom")` evaluate to in Haskell, and why?
   - In CEK rule **R5**, which environment gets extended with `x ↦ W`: the current `E1`, or the closure's `E2`?
   <details>
   <summary>Prediction Answers</summary>

   - `7`.
   - `1`—Haskell uses lazy evaluation (CBN + graph reduction), so `fst` never forces the second pair component.
   - The closure's captured environment **`E2`** (`update E2 x W`), preserving lexical scoping.

   </details>

1. **5-Minute GHCi Warm-Up:** Open GHCi, run `:set -Wall`, and execute the four commands below just to verify your fingers and environment are warm:
   ```ghci
   :set -Wall
   :t foldr
   :i (<*>)
   :i Monoid
   ```

2. **One Tiny Sanity Fix:** Spot and mentally fix the 2 tiny bugs below (no need to write a whole project):
   ```haskell
   badNeg = abs -7
   badRead = read "42" + 1
   ```
   *(Check: why does the second one actually work if `1` is polymorphic, vs `read "42"` alone?)*

- **Edge Cases to Keep Top-of-Mind Tomorrow:**
  - Empty lists `[]`, singletons `[x]`, `Empty` / `Leaf` trees, duplicate pivots in `quicksort`, negative inputs to `Int` recursions, and cycles in graphs.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
ghci> :set -Wall
ghci> :t foldr
foldr :: Foldable t => (a -> b -> b) -> b -> t a -> b
ghci> abs (-7 :: Int)
7
ghci> (read "42" :: Int) + 1
43
```

</details>

<details>
<summary>Solutions</summary>

1. Running `:t foldr`, `:i (<*>)`, and `:i Monoid` confirms fixities (`infixl 4 <*>`) and class methods in seconds if you ever forget a signature under exam pressure.
2. `badNeg` fails because `abs -7` parses as `abs - 7` $\to$ fix: `abs (-7)`. For `read "42" + 1`, `(read "42" :: Int) + 1` removes any type ambiguity (`read "42"` alone fails with `Ambiguous type variable`).

You're ready—good luck on the COMP2312 exam!

</details>
