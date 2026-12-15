[← Day 28](day-28.md) | [Index](../README.md) | [Day 30 →](day-30.md)

# Day 29 — Speed Drills, GHC `-Wall` Error Triage & Transcript Formatting

- **Phase:** 5 — Sample Paper Walkthroughs, Timed Mocks & Exam Polishing
- **Syllabus:** `SYNTAX_AND_TECHNIQUES.md` §§1, 3, 5, 11 + `Sample Question Paper.pdf` Submission Rules
- **Slides & PDFs:** [Sample Question Paper.pdf](../slides/Sample%20Question%20Paper/Sample%20Question%20Paper.pdf), [Haskell_Lecture_11.pdf](../slides/Week%204%20Lectures/Haskell_Lecture_11.pdf), [Haskell_Lecture_12.pdf](../slides/Week%204%20Lectures/Haskell_Lecture_12.pdf)
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) (§§1, 3, 5, 11)
- **Target Time:** 1.5 hours

---

## 1. Reading Material

- **Reference Sections:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) §§1 (*GHC, GHCi & Layout*), 3 (*Operator Precedence*), 5 (*Typeclasses*), and 11 (*Submission Format*).
- **Exam Paper Notes:** [Sample Question Paper.pdf](../slides/Sample%20Question%20Paper/Sample%20Question%20Paper.pdf) Page 1 (*General Notes*).

---

## 2. How It Works

### The 6 Most Common GHC Errors in an Exam (and 10-Second Fixes)

| GHC Error / `-Wall` Warning | Root Cause | 10-Second Fix |
|---|---|---|
| `Ambiguous type variable ‘a0’ arising from a use of ‘read’` | `read "42"` has no concrete result type in context | Annotate: `(read "42" :: Int)` or use `readLn :: IO Int` |
| `Pattern match(es) are non-exhaustive` (`-Wall`) | Missing `[]`, `Empty`, `Nothing`, or `otherwise` case | Add base/empty cases explicitly; never leave partial matches |
| `Couldn't match expected type ‘Double’ with actual type ‘Int’` | Using `(/)` on `Int` (e.g. `length xs / 2`) or mixing `Int` & `Integer` | Use `div` for integer division, or `fromIntegral` before `(/)` |
| `Occurs check: cannot construct the infinite type: a ~ [a]` | Missing parentheses on `(x:xs)`, or returning `x : x` instead of `x : [x]` | Write `(x:xs)` in patterns; verify list vs element types |
| `Not in scope: data constructor ...` / `Variable not in scope` | Missing `import`, or lowercase constructor / uppercase variable typo | Check imports (`Data.Graph`, `Data.Monoid`, `Data.Ix`, `Control.Monad`) & capitalization |
| `No instance for (Eq (a -> a))` / `(Num (Sum Int))` / `(Show (ZipList a))` | Deriving `Eq`/`Show` on a type containing functions, using `+` on `Sum`, or printing `ZipList` directly | Remove impossible `deriving`, use `<>` on `Sum`, unwrap `getZipList` |

### GHCi Inspection Fluency (`:t`, `:i`, `:sprint`)
- `:t expr` — check type before composing (`:t altMap`, `:t buildG`, `:t (<*>)`).
- `:i Name` — inspect operator precedence (`infixl 4 <*>`, `infixr 6 <>`, `infixr 0 $`) and typeclass instances (`:i Monoid`, `:i Ix`).
- `:sprint x` — inspect whether a binding is an unevaluated thunk (`_`) or partially/fully evaluated.

### Clean `.txt` / `.docx` Submission Template
On exam day you submit **one `.docx` or `.txt` file** containing **both `.hs` scripts and GHCi execution transcripts**, clearly numbered:
```text
==================== Question 1 ====================
-- Q1.hs
quicksort :: (Ord a) => [a] -> [a]
quicksort []     = []
quicksort (x:xs) = quicksort [a | a <- xs, a <= x] ++ [x] ++ quicksort [a | a <- xs, a > x]
...

-- GHCi Execution Transcript:
ghci> :l Q1.hs
[1 of 1] Compiling Main             ( Q1.hs, interpreted )
Ok, one module loaded.
ghci> main
...
```

### Key Tricks for Today's Practice
- **Always enable `:set -Wall` at the start of GHCi:** It catches unused variables (`Defined but not used`), shadowed bindings (`This binding shadows...`), and non-exhaustive patterns before you paste your transcript.
- **Type-driven implementation (`Drill 6`):** When an exam gives you a type signature, match the constructors (`a -> [a] -> [a]`, `Eq a => [a] -> [a]`) and ask what minimal total/clean function fits both the type and sample cases.

---

## 3. Practice Questions

> **Starter File:** [Day29.hs](../practise/Day29.hs) — complete **Drills 2, 3, and 6 ONLY**, and verify them directly in GHCi!
>
> [!IMPORTANT]
> **Skip Legacy Drills 1, 4, and 5 in `Day29.hs`:** `Wrap` `Monad` (`>>=`), `Parser`, and `do`-notation list monad (`pairsCond'`) are out of scope for COMP2312 Weeks 1–12. Test Drills 2, 3, and 6 directly in GHCi (`:l practise/Day29.hs`) rather than `./tests/run_day.sh 29`.

0. **Predict Before Running:** Without opening GHCi, name the exact GHC error produced by each line:
   - `read "123"`
   - `length [1,2,3] / 2`
   - `data Box = Box (Int -> Int) deriving (Eq, Show)`
   - `f x:xs = x`
   <details>
   <summary>Prediction Answers</summary>

   - `Ambiguous type variable ... arising from a use of ‘read’`.
   - `No instance for (Fractional Int) arising from a use of ‘/’` (or couldn't match `Int` with `Double`).
   - `No instance for (Eq (Int -> Int))` and `No instance for (Show (Int -> Int))` when deriving `Eq, Show`.
   - Parse/type error: `f x : xs` is parsed as `(f x) : xs`, not `f (x:xs)`!

   </details>

1. **Speed Drill — `Day29.hs` Drills 2, 3 & 6 (Target: < 12 minutes total):**
   - **Drill 2:** `foldTree :: (a -> b -> b -> b) -> b -> Tree a -> b` and `inorder :: Tree a -> [a]` using `foldTree`.
   - **Drill 3:** `goLeft`, `goRight`, `goUp :: Zipper a -> Maybe (Zipper a)`.
   - **Drill 6:** Implement `f1 :: a -> [a] -> [a]`, `f2 :: String -> String`, `f3 :: Eq a => [a] -> [a]`, and `f4 :: Int -> Int` matching:
     `f1 1 [2,3] == [1,2,3]`, `f2 "5" == "5"`, `f3 [1,2,1] == [1,1]`, and `f4 3 == 8`.

2. **GHC `-Wall` Error Triage (6 Broken Snippets in `/tmp/ErrorTriage.hs`):**
   Load each snippet into GHCi with `:set -Wall`, identify the compiler message, and fix all 6 in under 10 minutes:
   ```haskell
   -- 1. Ambiguous Read
   parseAdd = read "10" + 5

   -- 2. Non-exhaustive pattern (-Wall warning)
   secondElem (_:x:_) = x

   -- 3. Type mismatch (Int vs Double)
   halfLen xs = length xs / 2

   -- 4. Occurs check / missing parens
   badTail x:xs = xs

   -- 5. Not in scope / missing import & capitalization
   upperFirst (c:cs) = toUpper c : cs
   upperFirst []     = []

   -- 6. No instance for Eq / Num / Show
   data Action a = Act (a -> a) deriving (Show, Eq)
   sumZip xs ys = (+) <$> ZipList xs <*> ZipList ys
   ```

3. **Transcript Formatting Drill:** Pick your solution to Sample Q7 (`altMap`) or `Day29.hs` Drill 2 (`inorder`) and format a clean submission block containing the `.hs` code + GHCi session transcript (`:set -Wall`, `:l`, `:t`, and at least 3 edge-case calls).

- **Edge Cases to Test:**
  - `inorder Empty == []`; `goUp (t, []) == Nothing`; `goLeft (Empty, []) == Nothing`.
  - `f3 ([] :: [Int]) == []` and `f3 [1,2,3 :: Int] == [1]`.
  - All 6 repaired error-triage functions compile with **zero** warnings under `ghc -Wall -Werror -fno-code`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
:set -Wall
:l practise/Day29.hs
> let t = Node (2 :: Int) (Node 1 Empty Empty) (Node 3 Empty Empty)
> inorder t
[1,2,3]
> goLeft (t, []) >>= goUp
Just (Node 2 (Node 1 Empty Empty) (Node 3 Empty Empty),[])
> f1 (1 :: Int) [2,3] == [1,2,3] && f2 "5" == "5" && f3 [1,2,1 :: Int] == [1,1] && f4 3 == 8
True
```

</details>

<details>
<summary>Solutions</summary>

1. **`Day29.hs` Drills 2, 3 & 6:**
   ```haskell
   -- Drill 2
   foldTree :: (a -> b -> b -> b) -> b -> Tree a -> b
   foldTree _ z Empty        = z
   foldTree f z (Node x l r) = f x (foldTree f z l) (foldTree f z r)

   inorder :: Tree a -> [a]
   inorder = foldTree (\x l r -> l ++ [x] ++ r) []

   -- Drill 3
   goLeft, goRight, goUp :: Zipper a -> Maybe (Zipper a)
   goLeft  (Node x l r, cs) = Just (l, LeftCrumb x r : cs)
   goLeft  (Empty, _)       = Nothing
   goRight (Node x l r, cs) = Just (r, RightCrumb x l : cs)
   goRight (Empty, _)       = Nothing
   goUp    (t, LeftCrumb x r : cs)  = Just (Node x t r, cs)
   goUp    (t, RightCrumb x l : cs) = Just (Node x l t, cs)
   goUp    (_, [])                  = Nothing

   -- Drill 6
   f1 :: a -> [a] -> [a]
   f1 = (:)

   f2 :: String -> String
   f2 = id

   f3 :: Eq a => [a] -> [a]
   f3 []     = []
   f3 (x:xs) = filter (== x) (x:xs)

   f4 :: Int -> Int
   f4 x = x + 5
   ```

2. **6 Error Triage Fixes:**
   ```haskell
   import Control.Applicative (ZipList(..))
   import Data.Char (toUpper)

   -- 1. Annotate type for read
   parseAdd :: Int
   parseAdd = (read "10" :: Int) + 5

   -- 2. Return Maybe a so all patterns are total (zero -Wall warnings)
   secondElem :: [a] -> Maybe a
   secondElem (_:x:_) = Just x
   secondElem _       = Nothing

   -- 3. Convert Int to Double with fromIntegral
   halfLen :: [a] -> Double
   halfLen xs = fromIntegral (length xs) / 2

   -- 4. Parenthesize (x:xs) and handle []
   safeTail :: [a] -> [a]
   safeTail (_:xs) = xs
   safeTail []     = []

   -- 5. Import Data.Char (toUpper)
   upperFirst :: String -> String
   upperFirst (c:cs) = toUpper c : cs
   upperFirst []     = []

   -- 6. Cannot derive Show/Eq on functions; unwrap ZipList with getZipList
   newtype Action a = Act (a -> a)

   sumZip :: [Int] -> [Int] -> [Int]
   sumZip xs ys = getZipList $ (+) <$> ZipList xs <*> ZipList ys
   ```

</details>
