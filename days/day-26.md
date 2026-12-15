[← Day 25](day-25.md) | [Index](../README.md) | [Day 27 →](day-27.md)

# Day 26 — Full Timed Mock Exam #1 (150-Minute Closed-Book Simulation)

- **Phase:** 5 — Sample Paper Walkthroughs, Timed Mocks & Exam Polishing
- **Syllabus:** Full Weeks 1–12 + `Sample Question Paper.pdf` Format
- **Slides & PDFs:** [Sample Question Paper.pdf](../slides/Sample%20Question%20Paper/Sample%20Question%20Paper.pdf), [CEK Machine Rules.pdf](../slides/Week%2012%20Lectures/CEK%20Machine%20Rules.pdf), plus Weeks 1–12 Reference
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md)
- **Target Time:** 150 minutes (strict closed-book simulation) + 20 minutes grading & logging

---

## 1. Reading Material

- **Exam Rules Review:** Re-read [Sample Question Paper.pdf](../slides/Sample%20Question%20Paper/Sample%20Question%20Paper.pdf) Page 1 (*General Notes*).
- **Closed-Book Rule:** Close [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) and all slides before starting the 150-minute timer. Use only your editor + GHCi (`:set -Wall`).

---

## 2. How It Works

### Mock Exam #1 Protocol (10 × `[10]` = 100 Marks in 150 Minutes)
1. Set a **150-minute timer** (~15 minutes per question).
2. Answer **Q1–Q5** using the **in-scope** functions in [Day26.hs](../practise/Day26.hs) (and verify them directly in GHCi!).
3. Answer **Q6–Q10** in a fresh `/tmp/Mock1_W10_12.hs` (and on paper/text for the induction proof & CEK trace) covering Weeks 10–12 (`Applicative`, Structural Induction, CEK R1–R5, `Monoid` + `Data.Ix`, Functional I/O).
4. Record your score, `-Wall` warnings, and slowest questions in [ERROR_LOG.md](../ERROR_LOG.md) so [Day 27](day-27.md) repairs the exact bottlenecks.

> [!IMPORTANT]
> **In-Scope vs. Legacy Notice for [Day26.hs](../practise/Day26.hs):**
> - **Use:** `Q1` (`rleEncode`, `rleDecode`, `longestStreak`), `Q2` (`initsF`, `NonEmpty` `Functor`/`Semigroup`), `Q3` (`Tree` `foldTree`/`Functor`, `Zipper` `goLeft`/`goRight`/`goUp`/`topMost`/`replaceSubtreeAt`), `Q4` (`Graph` `shortestUnweightedPath`, `lookAndSay`), and `Expr`/`Value`/`eval` (lexical closures `VClos`).
> - **Skip:** `Q6 Parser` (`parensDepth`, `Alternative` parser combinators)—out of scope for COMP2312 Weeks 1–12.
> - Because `./tests/run_day.sh 26` checks `parensDepth`, test your completed `Day26.hs` functions directly in GHCi instead of running `run_day.sh 26`.

### Key Tricks for Today's Practice
- **Don't burn 40 minutes on one stuck question:** If a bug blocks you for > 12 minutes, stub/comment what compiles cleanly, move to the next question, and return at minute 130.
- **Zero-warning habit:** Keep `:set -Wall` active in GHCi at all times—missing pattern cases cost easy marks.

---

## 3. Practice Questions

> **Starter File (Q1–Q5):** [Day26.hs](../practise/Day26.hs) *(test in-scope Q1–Q4 + `eval` directly in GHCi; skip `parensDepth`)*
> **Self-Contained Script (Q6–Q10):** `/tmp/Mock1_W10_12.hs`

0. **Predict Before Running (Pre-Exam 2-Minute Warmup):**
   - What does `foldr (\x acc -> [] : map (x :) acc) [[]]` return on `[1, 2, 3]`?
   - In `Day26.hs` `eval [] lexE` where `lexE = ((\x -> (\f -> f 5) (\y -> x)) 1)`, why must `eval` return `Right (VInt 1)` rather than a variable-lookup error?
   - What is the `Applicative` result of `(+) <$> ZipList [1,2,3] <*> pure 10`?
   <details>
   <summary>Prediction Answers</summary>

   - `[[], [1], [1,2], [1,2,3]]` (that's `initsF`!).
   - Because `ELam "y" (EVar "x")` captures `x -> VInt 1` in its `VClos` closure (**lexical scoping**), even though `"f"` is later applied in a scope where `"x"` isn't rebound.
   - `ZipList [11, 12, 13]` (`pure 10` creates `ZipList (repeat 10)`).

   </details>

### Mock Exam #1 Paper (100 Marks — 150 Minutes)

1. **Q1 `[10]` (Lists & RLE — `Day26.hs`):** Implement `rleEncode :: Eq a => [a] -> [(a, Int)]`, `rleDecode :: [(a, Int)] -> [a]`, and `longestStreak :: Eq a => [a] -> Int` (returning `0` on `[]`).

2. **Q2 `[10]` (Folds & `NonEmpty` — `Day26.hs`):** Implement `initsF :: [a] -> [[a]]` using `foldr`, plus `Functor` and `Semigroup` instances for `newtype NonEmpty a = NE (a, [a])`.

3. **Q3 `[10]` (Trees & Zippers — `Day26.hs`):** Implement `foldTree`, `instance Functor Tree`, total `goLeft`/`goRight`/`goUp`, `topMost`, and `replaceSubtreeAt :: [Char] -> Tree a -> Tree a -> Maybe (Tree a)` (using `'L'`/`'R'` directions).

4. **Q4 `[10]` (BFS Graph Path & Infinite Streams — `Day26.hs`):** Implement cycle-safe `shortestUnweightedPath :: Eq a => Graph a -> a -> a -> Maybe [a]` (returning shortest path including `start` and `goal`) and infinite stream `lookAndSay :: [String]` (`"1"`, `"11"`, `"21"`, `"1211"`, ...).

5. **Q5 `[10]` (Lexical Closure Evaluator — `Day26.hs` `eval`):** Implement `eval :: Env -> Expr -> Either String Value` over `ELit`, `EVar`, `ELam`, `EApp` using lexical closures `VClos String Expr Env` (return `Left ...` on unbound variables or applying a `VInt`).

6. **Q6 `[10]` (Week 10 — `Applicative`):**
   Given `data Order = Order { oItem :: Maybe String, oQty :: Maybe Int, oPrice :: Maybe Double }`:
   - Write `orderTotal :: Order -> Maybe (String, Double)` using `(<$>)` and `(<*>)` (return `Nothing` if any field is `Nothing` or `qty <= 0`).
   - Using `ZipList`, write `pairwiseMaxDiff :: [Int] -> [Int] -> Int` returning the maximum `abs (a - b)` across paired elements (`0` if either list is empty).

7. **Q7 `[10]` (Week 11 — Structural Induction):**
   Given `sumList [] = 0; sumList (x:xs) = x + sumList xs`, prove by **structural induction on lists** that for all finite lists `xs :: [Int]` and `ys :: [Int]`:
   `sumList (xs ++ ys) = sumList xs + sumList ys`.

8. **Q8 `[10]` (Week 12 — CEK Machine R1–R5):**
   Trace the complete CEK machine execution `(C | E | K)` using rules **R1–R5** for:
   `(((\x -> \y -> y) (\a -> a)) (\b -> b)) | [] | []` *(wait—make sure you differentiate it from Day 23! Trace `((\x -> \y -> x) (\a -> a)) (\b -> b) | [] | []`)*
   Show every transition label (`R1`–`R5`) and final closure.

9. **Q9 `[10]` (Week 12 — `Monoid` & `Data.Ix`):**
   - Define `newtype Count = Count { getCount :: Int }` with `Semigroup`/`Monoid` under addition.
   - Write `inBoundsSum :: (Ix a) => (a, a) -> [(a, Count)] -> Int` summing counts whose key satisfies `inRange bounds k` via `mconcat`.

10. **Q10 `[10]` (Week 12 — Functional I/O):**
    Write `echoFilter :: IO ()` that uses `forM` or a recursive `do` loop to read 5 lines from stdin, skips blank lines, uses `when` to warn `"[long line]"` when `length line > 20`, and prints the kept lines numbered `1: ...` using `mapM_`.

11. **Debug the Error:** Load and fix this broken Mock #1 excerpt:
    ```haskell
    badEval :: [(String, Value)] -> Expr -> Either String Value
    badEval env (EApp f arg) = case badEval env f of
      Left err -> Left err
      Right (VClos x body _) ->
        case badEval env arg of
          Left err -> Left err
          Right va -> badEval ((x, va) : env) body  -- dynamic scope bug!
    ```

- **Edge Cases to Test:**
  - `longestStreak ([] :: [Int]) == 0`; `initsF ([] :: [Int]) == [[]]`.
  - `replaceSubtreeAt "LL" ...` on a shallow tree returns `Nothing`.
  - `shortestUnweightedPath [('A',['A']),('B',[])] 'A' 'B' == Nothing` (self-loop doesn't hang).
  - `orderTotal (Order (Just "Pen") (Just 0) (Just 2.5)) == Nothing`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
:l practise/Day26.hs
> rleEncode "aaabbc"
[('a',3),('b',2),('c',1)]
> rleDecode [('a',3),('b',2),('c',1)]
"aaabbc"
> longestStreak [1,1,2,2,2,3 :: Int]
3
> initsF [1,2,3 :: Int]
[[],[1],[1,2],[1,2,3]]
> NE ('a',"bc") <> NE ('d',"e")
NE ('a',"bcde")
> replaceSubtreeAt "L" (Node 99 Empty Empty) (Node (1 :: Int) (Node 2 Empty Empty) (Node 3 Empty Empty))
Just (Node 1 (Node 99 Empty Empty) (Node 3 Empty Empty))
> shortestUnweightedPath [('A',['B','C']),('B',['D']),('C',['D']),('D',[])] 'A' 'D'
Just "ABD"
> take 5 lookAndSay
["1","11","21","1211","111221"]
> eval [] (EApp (ELam "x" (EApp (ELam "f" (EApp (EVar "f") (ELit 5))) (ELam "y" (EVar "x")))) (ELit 1))
Right (VInt 1)
```

</details>

<details>
<summary>Solutions & Marking Guide</summary>

**Q1–Q5 (`practise/Day26.hs`):**
```haskell
import Data.List (group)

-- Q1
rleEncode :: Eq a => [a] -> [(a, Int)]
rleEncode = map (\g -> (head g, length g)) . group

rleDecode :: [(a, Int)] -> [a]
rleDecode = concatMap (\(x, n) -> replicate n x)

longestStreak :: Eq a => [a] -> Int
longestStreak [] = 0
longestStreak xs = maximum (map snd (rleEncode xs))

-- Q2
initsF :: [a] -> [[a]]
initsF = foldr (\x acc -> [] : map (x :) acc) [[]]

instance Functor NonEmpty where
  fmap f (NE (x, xs)) = NE (f x, map f xs)

instance Semigroup (NonEmpty a) where
  NE (x, xs) <> NE (y, ys) = NE (x, xs ++ y : ys)

-- Q3
foldTree :: (a -> b -> b -> b) -> b -> Tree a -> b
foldTree _ z Empty        = z
foldTree f z (Node x l r) = f x (foldTree f z l) (foldTree f z r)

instance Functor Tree where
  fmap f = foldTree (\x l r -> Node (f x) l r) Empty

goLeft, goRight, goUp :: Zipper a -> Maybe (Zipper a)
goLeft  (Node x l r, cs) = Just (l, LeftCrumb x r : cs)
goLeft  (Empty, _)       = Nothing
goRight (Node x l r, cs) = Just (r, RightCrumb x l : cs)
goRight (Empty, _)       = Nothing
goUp    (t, LeftCrumb x r : cs)  = Just (Node x t r, cs)
goUp    (t, RightCrumb x l : cs) = Just (Node x l t, cs)
goUp    (_, [])                  = Nothing

topMost :: Zipper a -> Zipper a
topMost z@(_, []) = z
topMost z         = maybe z topMost (goUp z)

replaceSubtreeAt :: [Char] -> Tree a -> Tree a -> Maybe (Tree a)
replaceSubtreeAt dirs newSub root = go dirs (root, [])
  where
    go []       (_, cs) = Just (fst (topMost (newSub, cs)))
    go ('L':ds) z       = goLeft z >>= go ds
    go ('R':ds) z       = goRight z >>= go ds
    go _        _       = Nothing

-- Q4
shortestUnweightedPath :: Eq a => Graph a -> a -> a -> Maybe [a]
shortestUnweightedPath g start goal = bfs [[start]] [start]
  where
    bfs [] _ = Nothing
    bfs (path:queue) visited
      | cur == goal = Just (reverse path)
      | otherwise   =
          let nbrs = [n | n <- maybe [] id (lookup cur g), n `notElem` visited]
          in bfs (queue ++ [n : path | n <- nbrs]) (visited ++ nbrs)
      where cur = head path

lookAndSay :: [String]
lookAndSay = iterate step "1"
  where
    step = concatMap (\grp -> show (length grp) ++ [head grp]) . group

-- Q5 (eval)
eval :: Env -> Expr -> Either String Value
eval _   (ELit n)     = Right (VInt n)
eval env (EVar x)     = case lookup x env of
  Just v  -> Right v
  Nothing -> Left ("Unbound variable: " ++ x)
eval env (ELam x b)   = Right (VClos x b env)
eval env (EApp f arg) = do
  vf <- eval env f
  va <- eval env arg
  case vf of
    VClos x body closEnv -> eval ((x, va) : closEnv) body
    VInt _               -> Left "Cannot apply an integer"
```

**Q6 (`Applicative`):**
```haskell
import Control.Applicative (ZipList(..))

data Order = Order { oItem :: Maybe String, oQty :: Maybe Int, oPrice :: Maybe Double }

orderTotal :: Order -> Maybe (String, Double)
orderTotal o =
  let validQty = case oQty o of Just q | q > 0 -> Just q; _ -> Nothing
  in (\item q p -> (item, fromIntegral q * p)) <$> oItem o <*> validQty <*> oPrice o

pairwiseMaxDiff :: [Int] -> [Int] -> Int
pairwiseMaxDiff xs ys =
  case getZipList ((\a b -> abs (a - b)) <$> ZipList xs <*> ZipList ys) of
    []    -> 0
    diffs -> maximum diffs
```

**Q7 (Structural Induction Proof):**
- *Base Case (`xs = []`):* `sumList ([] ++ ys) = sumList ys = 0 + sumList ys = sumList [] + sumList ys`.
- *IH:* Assume `sumList (xs' ++ ys) = sumList xs' + sumList ys`.
- *Inductive Step (`xs = x : xs'`):*
  ```text
  sumList ((x : xs') ++ ys)
    = sumList (x : (xs' ++ ys))           [def. ++]
    = x + sumList (xs' ++ ys)              [def. sumList]
    = x + (sumList xs' + sumList ys)       [by IH]
    = (x + sumList xs') + sumList ys       [associativity of +]
    = sumList (x : xs') + sumList ys       [def. sumList]
  ```

**Q8 (CEK Trace for `((\x -> \y -> x) (\a -> a)) (\b -> b) | [] | []`):**
```text
   ((\x -> \y -> x) (\a -> a)) (\b -> b) | [] | []
-> (R2) (\x -> \y -> x) (\a -> a) | [] | ([-] (\b -> b) []) : []
-> (R2) \x -> \y -> x | [] | ([-] (\a -> a) []) : ([-] (\b -> b) []) : []
-> (R3) cl(\x -> \y -> x, []) | [] | ([-] (\a -> a) []) : ([-] (\b -> b) []) : []
-> (R4) \a -> a | [] | (cl(\x -> \y -> x, []) [-]) : ([-] (\b -> b) []) : []
-> (R3) cl(\a -> a, []) | [] | (cl(\x -> \y -> x, []) [-]) : ([-] (\b -> b) []) : []
-> (R5) \y -> x | [x -> cl(\a -> a, [])] | ([-] (\b -> b) []) : []
-> (R3) cl(\y -> x, [x -> cl(\a -> a, [])]) | [x -> cl(\a -> a, [])] | ([-] (\b -> b) []) : []
-> (R4) \b -> b | [] | (cl(\y -> x, [x -> cl(\a -> a, [])]) [-]) : []
-> (R3) cl(\b -> b, []) | [] | (cl(\y -> x, [x -> cl(\a -> a, [])]) [-]) : []
-> (R5) x | [y -> cl(\b -> b, []), x -> cl(\a -> a, [])] | []
-> (R1) \a -> a | [] | []
-> (R3) cl(\a -> a, []) | [] | []
```

**Q9 (`Monoid` & `Data.Ix`):**
```haskell
import Data.Ix (Ix(..))

newtype Count = Count { getCount :: Int } deriving (Eq, Show)
instance Semigroup Count where Count a <> Count b = Count (a + b)
instance Monoid Count where mempty = Count 0

inBoundsSum :: Ix a => (a, a) -> [(a, Count)] -> Int
inBoundsSum bounds kvs = getCount $ mconcat [c | (k, c) <- kvs, inRange bounds k]
```

**Q10 (Functional I/O):**
```haskell
import Control.Monad (forM, when)

echoFilter :: IO ()
echoFilter = do
  linesIn <- forM [1..5 :: Int] $ \i -> do
    putStr ("Line " ++ show i ++ ": ")
    l <- getLine
    when (length l > 20) $ putStrLn "[long line]"
    return l
  let kept = filter (not . null) linesIn
  mapM_ (\(idx, txt) -> putStrLn (show idx ++ ": " ++ txt)) (zip [1 :: Int ..] kept)
```

**Debug the Error:** `badEval` ignored the captured closure environment `closEnv` and evaluated `body` in the caller's `env` (**dynamic scoping** instead of **lexical scoping**)! Change `Right (VClos x body _)` to `Right (VClos x body closEnv)` and call `badEval ((x, va) : closEnv) body`.

</details>
