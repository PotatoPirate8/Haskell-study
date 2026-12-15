[← Day 27](day-27.md) | [Index](../README.md) | [Day 29 →](day-29.md)

# Day 28 — Full Timed Mock Exam #2 (150-Minute Simulation, Weeks 7–12 Focus)

- **Phase:** 5 — Sample Paper Walkthroughs, Timed Mocks & Exam Polishing
- **Syllabus:** Full Weeks 1–12 (Weighted toward Weeks 7–12 + Sample Paper Format)
- **Slides & PDFs:** [Sample Question Paper.pdf](../slides/Sample%20Question%20Paper/Sample%20Question%20Paper.pdf), [CEK Machine Rules.pdf](../slides/Week%2012%20Lectures/CEK%20Machine%20Rules.pdf), plus Weeks 7–12 Lectures
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md)
- **Target Time:** 150 minutes (strict simulation) + 20 minutes grading & review

---

## 1. Reading Material

- **Closed-Book Simulation:** No notes or slides during the 150-minute timer. Keep only your editor and GHCi (`:set -Wall`) open.
- **Afterward:** Cross-check weak points against [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) and update [ERROR_LOG.md](../ERROR_LOG.md).

---

## 2. How It Works

### Mock Exam #2 Structure (10 × `[10]` = 100 Marks in 150 Minutes)
- **Q1–Q4 (from [Day28.hs](../practise/Day28.hs)):** Strings/lists (`caesar`, `mergeUnique`), `BExpr` AST folds (`foldBExpr`, `varsB`, `evalB`), custom typeclasses (`Invertible`) & graph `connectedComponents`, and infinite/Collatz recursion (`collatz`, `longestCollatz100`).
- **Q5–Q10 (Self-Contained Weeks 10–12 Exam Questions in `/tmp/Mock2_W10_12.hs`):** `Applicative` (`ZipList`/`Maybe`), Structural Induction on `BExpr`, CEK Machine R1–R5 trace, `Monoid` + `Data.Ix`, `forM`/`when` I/O script, and Inductive/Cyclic Graph reachability.

> [!IMPORTANT]
> **In-Scope vs. Legacy Notice for [Day28.hs](../practise/Day28.hs):**
> - **Use:** `Q1` (`caesar`, `mergeUnique`), `Q2` (`BExpr`, `foldBExpr`, `varsB`, `evalB`), `Q3` (`Invertible` instances for `Bool`, `(a, b)`, `Tree a`, plus `connectedComponents`), and `Q4` (`collatz`, `longestCollatz100`).
> - **Skip:** `Q5` (`Parser`/`kvList` and `State`/`numberLines`)—both are out of scope for COMP2312 Weeks 1–12.
> - Because `./tests/run_day.sh 28` tests `kvList` and `numberLines`, test your completed Q1–Q4 functions directly in GHCi (`:l practise/Day28.hs`).

### Key Tricks for Today's Practice
- **Negative shifts in `caesar`:** Use `(ord c - base + shift) \`mod\` 26` (`mod`, **not** `rem`!), because `(-1) \`mod\` 26 == 25` whereas `(-1) \`rem\` 26 == -1`.
- **Deduplicate on every branch of `mergeUnique`:** Even when one list runs out (`mergeUnique [] ys`), still deduplicate the remaining tail (`[2,2,3]` $\to$ `[2,3]`)!
- **Draft final `.txt` submission formatting:** Practice pasting your `.hs` code + GHCi transcripts cleanly just as required on exam day.

---

## 3. Practice Questions

> **Starter File (Q1–Q4):** [Day28.hs](../practise/Day28.hs) *(test Q1–Q4 directly in GHCi; skip `Q5 Parser`/`State`)*
> **Self-Contained Script (Q5–Q10):** `/tmp/Mock2_W10_12.hs`

0. **Predict Before Running (2-Minute Warmup):**
   - What does `(-3) \`mod\` 26` evaluate to vs `(-3) \`rem\` 26`?
   - In `instance Invertible a => Invertible (Tree a)`, what happens if `invert` swaps `l` and `r` AND inverts `x`? What is `invert (Node True (Node False Empty Empty) Empty)`?
   - What is the `Monoid` result of `mconcat [EQ, GT, LT]`?
   <details>
   <summary>Prediction Answers</summary>

   - `(-3) \`mod\` 26 == 23` vs `(-3) \`rem\` 26 == -3`.
   - `Node False Empty (Node True Empty Empty)`.
   - `GT` (left-biased: `EQ <> GT = GT`, `GT <> LT = GT`).

   </details>

### Mock Exam #2 Paper (100 Marks — 150 Minutes)

1. **Q1 `[10]` (Strings & Ordered Deduplication — `Day28.hs`):**
   - Implement `caesar :: Int -> String -> String` shifting `'a'..'z'` and `'A'..'Z'` cyclically while leaving punctuation/spaces unchanged (must handle negative shifts too).
   - Implement `mergeUnique :: Ord a => [a] -> [a] -> [a]` merging two sorted lists into a single sorted list with duplicates removed.

2. **Q2 `[10]` (AST Fold & Safe Evaluation — `Day28.hs`):**
   Given `data BExpr = BVal Bool | BVar String | Not BExpr | And BExpr BExpr | Or BExpr BExpr`:
   - Implement `foldBExpr`, `varsB :: BExpr -> [String]` (unique variable names in order of appearance), and `evalB :: [(String, Bool)] -> BExpr -> Maybe Bool` (`Nothing` if any variable is missing).

3. **Q3 `[10]` (Custom Typeclass & Graph Components — `Day28.hs`):**
   - Implement `Invertible` instances for `Bool` (`not`), `(a, b)` (invert both components), and `Tree a` (invert root value and swap/invert subtrees).
   - Implement `connectedComponents :: Eq a => AdjGraph a -> [[a]]` partitioning an undirected adjacency graph into connected components.

4. **Q4 `[10]` (Sequences & Maximum — `Day28.hs`):**
   Implement `collatz :: Integer -> [Integer]` (terminating at `1`: even $\to n \text{ `div` } 2$, odd $\to 3n + 1$) and `longestCollatz100 :: Integer` (the starting number in `1..100` with the longest sequence).

5. **Q5 `[10]` (Week 10 — `Applicative`):**
   - Write `zipSum3 :: [Int] -> [Int] -> [Int] -> [Int]` using `ZipList` and `(\a b c -> a + b + c)` (`<$>` / `<*>`).
   - Write `safePairSum :: Maybe Int -> Maybe Int -> Maybe Int` using applicative style, and explain why `[(+1), (*2)] <*> [10, 20]` has 4 elements while `getZipList (ZipList [(+1), (*2)] <*> ZipList [10, 20])` has 2.

6. **Q6 `[10]` (Week 11 — Structural Induction on `BExpr`):**
   Define `countOps :: BExpr -> Int` (`BVal`/`BVar` $\to 0$, `Not e` $\to 1 + \text{countOps } e$, `And`/`Or` $\to 1 + \text{countOps } l + \text{countOps } r`) and `countLeaves :: BExpr -> Int` (`BVal`/`BVar` $\to 1$, `Not e` $\to \text{countLeaves } e$, `And`/`Or` $\to \text{countLeaves } l + \text{countLeaves } r`).
   Prove by **structural induction on `BExpr`** that for every finite `e :: BExpr`:
   `countLeaves e <= countOps e + 1`.

7. **Q7 `[10]` (Week 11/12 — Evaluation & CEK R1–R5):**
   - **(a)** In `((\x -> 5) (1 `div` 0))`, state whether it terminates under CBV and under CBN (with reason).
   - **(b)** Trace `((\x -> x) (\y -> y)) (\z -> z) | [] | []` through the CEK machine rules **R1–R5**.

8. **Q8 `[10]` (Week 12 — `Monoid` & `Data.Ix`):**
   - Write `rankItems :: [(String, Int, Int)] -> [(String, Int, Int)]` sorting by `(priority desc, cost asc, name asc)` using `Ordering`'s `Monoid` instance.
   - Using `Data.Ix`, write `diagonalCoords :: Int -> [(Int, Int)]` returning all `(i, i)` in `range ((0, 0), (n, n))` where `inRange ((0, 0), (n, n)) (i, i)` holds.

9. **Q9 `[10]` (Week 12 — `forM` & `when` I/O Script):**
   Write `gradeEntry :: [String] -> IO [(String, Int)]` using `forM` to prompt `"Score for <student>: "`, read an `Int`, use `when (score < 0 || score > 100)` to print `"Warning: out of 0..100 range"`, and return the list of `(student, score)` pairs.

10. **Q10 `[10]` (Week 9/10 — Cyclic Graph & Cycle-Safe BFS/DFS):**
    Build a cyclic directed graph of 5 nodes `0..4` (`[(0, [1, 2]), (1, [3]), (2, [3, 4]), (3, [0]), (4, [])]`) using **tying the knot** (`data GGraph a = GGNode a [GGraph a]`), and write `reachableFrom0 :: [Int]` collecting all visited node IDs without looping forever on `3 -> 0`.

11. **Debug the Error:** Fix the bug in this broken `mergeUnique` and `longestCollatz100`:
    ```haskell
    badMerge :: Ord a => [a] -> [a] -> [a]
    badMerge [] ys = ys               -- Bug 1: fails if ys has duplicates like [2,2,3]!
    badMerge xs [] = xs               -- Bug 2: fails if xs has duplicates!
    badMerge (x:xs) (y:ys)
      | x < y     = x : badMerge xs (y:ys)
      | x > y     = y : badMerge (x:xs) ys
      | otherwise = x : badMerge xs ys -- Bug 3: fails if x==y appears again in xs or ys!
    ```

- **Edge Cases to Test:**
  - `caesar (-3) "abc!" == "xyz!"`.
  - `mergeUnique [1,1,2] [2,2,3] == [1,2,3]`.
  - `evalB [("p", True)] (And (BVar "p") (BVar "q")) == Nothing`.
  - `connectedComponents ([] :: AdjGraph Int) == []`.
  - `collatz 1 == [1]`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
:l practise/Day28.hs
> caesar 3 "xyz!"
"abc!"
> mergeUnique [1,2,4,5 :: Int] [2,3,5,6]
[1,2,3,4,5,6]
> varsB (And (BVar "p") (Not (BVar "q")))
["p","q"]
> evalB [("p",True),("q",False)] (And (BVar "p") (Not (BVar "q")))
Just True
> invert (True, False)
(False,True)
> invert (Node True (Node False Empty Empty) Empty)
Node False Empty (Node True Empty Empty)
> take 8 (collatz 6)
[6,3,10,5,16,8,4,2]
> longestCollatz100
97
```

</details>

<details>
<summary>Solutions & Marking Guide</summary>

**Q1–Q4 (`practise/Day28.hs`):**
```haskell
import Data.Char (chr, ord, isLower, isUpper)
import Data.List (nub, maximumBy)
import Data.Ord (comparing)

-- Q1
caesar :: Int -> String -> String
caesar shift = map shiftChar
  where
    shiftChar c
      | isLower c = chr (ord 'a' + (ord c - ord 'a' + shift) `mod` 26)
      | isUpper c = chr (ord 'A' + (ord c - ord 'A' + shift) `mod` 26)
      | otherwise = c

mergeUnique :: Ord a => [a] -> [a] -> [a]
mergeUnique [] ys = dedup ys
mergeUnique xs [] = dedup xs
mergeUnique (x:xs) (y:ys)
  | x < y     = x : mergeUnique (dropWhile (== x) xs) (y:ys)
  | x > y     = y : mergeUnique (x:xs) (dropWhile (== y) ys)
  | otherwise = x : mergeUnique (dropWhile (== x) xs) (dropWhile (== y) ys)

dedup :: Eq a => [a] -> [a]
dedup []     = []
dedup (x:xs) = x : dedup (dropWhile (== x) xs)

-- Q2
foldBExpr :: (Bool -> b) -> (String -> b) -> (b -> b) -> (b -> b -> b) -> (b -> b -> b) -> BExpr -> b
foldBExpr fVal fVar fNot fAnd fOr = go
  where
    go (BVal b)    = fVal b
    go (BVar v)    = fVar v
    go (Not e)     = fNot (go e)
    go (And e1 e2) = fAnd (go e1) (go e2)
    go (Or e1 e2)  = fOr (go e1) (go e2)

varsB :: BExpr -> [String]
varsB = nub . foldBExpr (const []) (: []) id (++) (++)

evalB :: [(String, Bool)] -> BExpr -> Maybe Bool
evalB env = foldBExpr Just (`lookup` env) (fmap not) (\a b -> (&&) <$> a <*> b) (\a b -> (||) <$> a <*> b)

-- Q3
instance Invertible Bool where invert = not
instance (Invertible a, Invertible b) => Invertible (a, b) where
  invert (x, y) = (invert x, invert y)
instance Invertible a => Invertible (Tree a) where
  invert Empty        = Empty
  invert (Node x l r) = Node (invert x) (invert r) (invert l)

connectedComponents :: Eq a => AdjGraph a -> [[a]]
connectedComponents g = go (map fst g) []
  where
    go [] _ = []
    go (v:vs) visited
      | v `elem` visited = go vs visited
      | otherwise =
          let comp = bfs [v] [v]
          in comp : go vs (visited ++ comp)
    bfs [] seen = seen
    bfs (u:q) seen =
      let nbrs = [n | n <- maybe [] id (lookup u g), n `notElem` seen]
      in bfs (q ++ nbrs) (seen ++ nbrs)

-- Q4
collatz :: Integer -> [Integer]
collatz 1 = [1]
collatz n
  | even n    = n : collatz (n `div` 2)
  | otherwise = n : collatz (3 * n + 1)

longestCollatz100 :: Integer
longestCollatz100 = fst $ maximumBy (comparing snd) [(n, length (collatz n)) | n <- [1..100]]
```

**Q5 (`Applicative`):**
```haskell
import Control.Applicative (ZipList(..))

zipSum3 :: [Int] -> [Int] -> [Int] -> [Int]
zipSum3 xs ys zs = getZipList $ (\a b c -> a + b + c) <$> ZipList xs <*> ZipList ys <*> ZipList zs

safePairSum :: Maybe Int -> Maybe Int -> Maybe Int
safePairSum mx my = (+) <$> mx <*> my
```
`[]`'s `(<*>)` takes the **Cartesian product** (`2 × 2 = 4` combinations), whereas `ZipList`'s `(<*>)` zips **pairwise** (`zipWith ($)` $\to$ `2` elements).

**Q6 (Structural Induction on `BExpr`):**
- *Base Cases (`BVal b`, `BVar v`):* `countLeaves = 1 <= 0 + 1 = countOps + 1`.
- *Inductive Step 1 (`Not e`):* IH `countLeaves e <= countOps e + 1`.
  `countLeaves (Not e) = countLeaves e <= countOps e + 1 <= (1 + countOps e) + 1 = countOps (Not e) + 1`.
- *Inductive Step 2 (`And l r`, and identically `Or l r`):* IH `countLeaves l <= countOps l + 1` and `countLeaves r <= countOps r + 1`.
  `countLeaves (And l r) = countLeaves l + countLeaves r <= (countOps l + 1) + (countOps r + 1) = (1 + countOps l + countOps r) + 1 = countOps (And l r) + 1`.

**Q7 (CBV/CBN & CEK Trace):**
- **(a)** CBV **diverges/crashes** (`1 \`div\` 0` is evaluated before calling `\x -> 5`). CBN **terminates with `5`** (`(\x -> 5) (1 \`div\` 0)` is the outermost redex and ignores `x`).
- **(b)** `((\x -> x) (\y -> y)) (\z -> z) | [] | []`:
  `R2` $\to$ `R2` $\to$ `R3 (cl(\x->x, []))` $\to$ `R4` $\to$ `R3 (cl(\y->y, []))` $\to$ `R5 (x | [x->cl(\y->y,[])] | ([-] (\z->z) []):[])` $\to$ `R1 (\y->y | [] | ...)` $\to$ `R3` $\to$ `R4` $\to$ `R3 (cl(\z->z,[]))` $\to$ `R5 (y | [y->cl(\z->z,[])] | [])` $\to$ `R1 (\z->z | [] | [])` $\to$ `R3 (cl(\z->z, []) | [] | [])`.

**Q8 (`Monoid` & `Data.Ix`):**
```haskell
import Data.List (sortBy)
import Data.Ix (Ix(..))

rankItems :: [(String, Int, Int)] -> [(String, Int, Int)]
rankItems = sortBy (\(n1, p1, c1) (n2, p2, c2) ->
  compare p2 p1 <> compare c1 c2 <> compare n1 n2)

diagonalCoords :: Int -> [(Int, Int)]
diagonalCoords n = [(i, j) | (i, j) <- range ((0, 0), (n, n)), i == j]
```

**Q9 (`forM` & `when`):**
```haskell
import Control.Monad (forM, when)

gradeEntry :: [String] -> IO [(String, Int)]
gradeEntry students = forM students $ \name -> do
  putStr ("Score for " ++ name ++ ": ")
  s <- readLn :: IO Int
  when (s < 0 || s > 100) $ putStrLn "Warning: out of 0..100 range"
  return (name, s)
```

**Q10 (Cyclic Graph `GGraph`):**
```haskell
data GGraph a = GGNode a [GGraph a]

mkGGraph :: [(a, [Int])] -> GGraph a
mkGGraph table = head table'
  where
    table' = map (\(x, ns) -> GGNode x (map (table' !!) ns)) table

reachableFrom0 :: [Int]
reachableFrom0 = reverse (dfs [start] [])
  where
    start = mkGGraph [(0,[1,2]), (1,[3]), (2,[3,4]), (3,[0]), (4,[])]
    dfs [] visited = visited
    dfs (GGNode nid nbrs : q) visited
      | nid `elem` visited = dfs q visited
      | otherwise          = dfs (nbrs ++ q) (nid : visited)
```

**Debug the Error:** Deduplicate tails with `dedup` and advance past all equal duplicates using `dropWhile (== x)` (as in Q1 above).

</details>
