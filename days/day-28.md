[← Previous: Day 27](day-27.md) | [Index](../README.md) | [Next: Day 29 →](day-29.md)

# Day 28 — Full Timed Mock Exam #2

- **Phase:** 5 — Integration, Timed Mocks & Polishing
- **Syllabus:** Full Weeks 1–10 (Haskell only)
- **Target Time:** 2.5 hours (2 hr strict simulation + 30 min review)

---

## 1. Reading Material

- **No reading before starting.** Keep only GHC/GHCi open with `:set -Wall`.
- After finishing, compare your speed and accuracy against Mock Exam #1 ([Day 26](day-26.md)).

---

## 2. How It Works — Exam Simulation Rules

Focus today on **clean first-compile habits** and **time discipline**:
- Write explicit type signatures for *every* top-level function before implementing its body—this gives GHC exact information for crisp error messages.
- If a question asks for a specific typeclass (`Functor`, `Applicative`, `Monad`), write the minimal skeleton first (`fmap = undefined`, etc.) so the module loads while you fill pieces in.

### Key Tricks for Today's Practice
- **Q1 (`caesar` & `mergeUnique`):** Shift lowercase `'a'..'z'` by converting `ord c - ord 'a'`, adding `shift`, taking `` `mod` 26 `` (`mod` handles negative shifts properly unlike `rem`!), and converting back with `chr`. In `mergeUnique`, advance *both* lists when `x == y` so duplicates disappear.
- **Q2 (`evalB` via `foldBExpr`):** Make the fold return `Maybe Bool` (`BVal` $\rightarrow$ `Just`, `BVar` $\rightarrow$ `` `lookup` env ``, `Not` $\rightarrow$ `fmap not`, `And`/`Or` $\rightarrow$ `liftA2 (&&)` / `liftA2 (||)`).
- **Q3 (`connectedComponents`):** Maintain a global `visited` list across the node list; for each unvisited node `v`, run BFS to get `(visited', component)` and pass `visited'` forward!
- **Q4 (`collatz`):** Build the infinite sequence with `iterate`, then `length (takeWhile (/= 1) (collatz n)) + 1` computes sequence length, and `maximumBy (comparing collatzLen) [1..100]` finds the winner (`97`).
- **Q5 (`numberLines`):** Use `traverse (\line -> S (\n -> ((n, line), n + 1))) linesIn` inside `State Int`—`traverse` threads the incrementing line number automatically!

---

## 3. Practice Questions (2-Hour Full Mock Exam #2)

> **Starter File:** [Day28.hs](../practise/Day28.hs) | **Run Tests:** `./tests/run_day.sh 28` | **Log Score:** [ERROR_LOG.md](../ERROR_LOG.md)
>
> **Suggested Scoring Rubric (100 Marks):** Q1 (12) + Q2 (16) + Q3 (22) + Q4 (18) + Q5 (32).

### Q1 — Functions, Comprehensions & Recursion (15 mins)
1. Write `caesar :: Int -> String -> String` shifting lowercase letters `'a'..'z'` cleanly (wrap around with `mod 26`).
2. Write `mergeUnique :: Ord a => [a] -> [a] -> [a]` merging two sorted lists while removing duplicates.

### Q2 — Higher-Order Functions & ASTs (20 mins)
Given `data BExpr = BVal Bool | BVar String | Not BExpr | And BExpr BExpr | Or BExpr BExpr`:
1. Write `foldBExpr` (5 function arguments, one per constructor).
2. Using `foldBExpr`, implement `varsB :: BExpr -> [String]` and `evalB :: [(String, Bool)] -> BExpr -> Maybe Bool`.

### Q3 — Typeclasses & Inductive Graphs (25 mins)
1. Define `class Invertible a where invert :: a -> a` and give instances for `Bool`, `(a, b)` (requires `Invertible a, Invertible b`), and `Tree a` (mirroring the tree and inverting node values).
2. Given `type AdjGraph a = [(a, [a])]` (or your `Gr` inductive graph), write `connectedComponents :: Eq a => AdjGraph a -> [[a]]` for an undirected graph.

### Q4 — Evaluation Order, Laziness & Lambda Calculus (20 mins)
1. Define an infinite list `collatz :: Integer -> [Integer]` and use it to find the starting number in `[1..100]` with the longest sequence before hitting `1`.
2. Show CBV vs CBN steps for `(\x -> if x == 0 then 1 else x * 2) (3 - 3)`.
3. Determine whether $(\lambda x.\, x\, (\lambda y.\, y))\, (\lambda z.\, z\, a)$ has a normal form; if so, compute it.

### Q5 — Monads, `State`, and Parsing (40 mins)
1. Implement `Parser` and parse simple `key=val` pairs separated by commas (`"x=10, y=20"`) into `[(String, Int)]`.
2. Implement `State s a` (`Functor`, `Applicative`, `Monad`) and write `numberLines :: [String] -> [(Int, String)]` using `State Int` (or `zip` vs `State`—implement with `State` specifically to practice threading state).

- **Edge Cases to Test:** Negative shifts & non-lowercase characters in `caesar`, duplicate values across lists in `mergeUnique`, disconnected nodes in `connectedComponents`, and `numberLines [] == []`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> mergeUnique [1,2,4,5] [2,3,5,6]
[1,2,3,4,5,6]
> take 8 (collatz 6)
[6,3,10,5,16,8,4,2]
> parse kvList "x=10, y=20"
[([("x",10),("y",20)],"")]
```

</details>

<details>
<summary>Solutions</summary>

### Q1 — Functions, Comprehensions & Recursion
```haskell
import Data.Char (chr, isLower, ord)

caesar :: Int -> String -> String
caesar shift = map shiftChar
  where
    shiftChar c
      | isLower c = chr (ord 'a' + (ord c - ord 'a' + shift) `mod` 26)
      | otherwise = c

mergeUnique :: Ord a => [a] -> [a] -> [a]
mergeUnique [] ys = ys
mergeUnique xs [] = xs
mergeUnique (x:xs) (y:ys)
  | x < y     = x : mergeUnique xs (y:ys)
  | x > y     = y : mergeUnique (x:xs) ys
  | otherwise = x : mergeUnique xs ys
```

### Q2 — Higher-Order Functions & ASTs
```haskell
data BExpr = BVal Bool | BVar String | Not BExpr | And BExpr BExpr | Or BExpr BExpr
  deriving (Show, Eq)

foldBExpr :: (Bool -> b) -> (String -> b) -> (b -> b) -> (b -> b -> b) -> (b -> b -> b) -> BExpr -> b
foldBExpr fVal fVar fNot fAnd fOr = go
  where
    go (BVal b)  = fVal b
    go (BVar x)  = fVar x
    go (Not e)   = fNot (go e)
    go (And l r) = fAnd (go l) (go r)
    go (Or l r)  = fOr (go l) (go r)

varsB :: BExpr -> [String]
varsB = foldBExpr (const []) (:[]) id (++) (++)

evalB :: [(String, Bool)] -> BExpr -> Maybe Bool
evalB env = foldBExpr Just (`lookup` env) (fmap not)
  (\l r -> (&&) <$> l <*> r)
  (\l r -> (||) <$> l <*> r)
```

### Q3 — Typeclasses & Graphs
```haskell
class Invertible a where
  invert :: a -> a

instance Invertible Bool where
  invert = not

instance (Invertible a, Invertible b) => Invertible (a, b) where
  invert (a, b) = (invert a, invert b)

instance Invertible a => Invertible (Tree a) where
  invert Empty        = Empty
  invert (Node x l r) = Node (invert x) (invert r) (invert l)

type AdjGraph a = [(a, [a])]

connectedComponents :: Eq a => AdjGraph a -> [[a]]
connectedComponents g = go [] (map fst g)
  where
    neighbors v = maybe [] id (lookup v g)
    bfsComp vis [] = (vis, [])
    bfsComp vis (v:vs)
      | v `elem` vis = bfsComp vis vs
      | otherwise    = let (vis', rest) = bfsComp (v : vis) (vs ++ neighbors v)
                       in (vis', v : rest)
    go _ [] = []
    go vis (v:vs)
      | v `elem` vis = go vis vs
      | otherwise    = let (vis', comp) = bfsComp vis [v]
                       in comp : go vis' vs
```

### Q4 — Evaluation Order, Laziness & Lambda Calculus
1. **Collatz:**
   ```haskell
   import Data.List (maximumBy)
   import Data.Ord (comparing)

   collatz :: Integer -> [Integer]
   collatz = iterate (\k -> if even k then k `div` 2 else 3 * k + 1)

   collatzLen :: Integer -> Int
   collatzLen n = length (takeWhile (/= 1) (collatz n)) + 1

   longestCollatz100 :: Integer
   longestCollatz100 = maximumBy (comparing collatzLen) [1..100]  -- 97 (length 119)
   ```
2. **CBV vs CBN on `(\x -> if x == 0 then 1 else x * 2) (3 - 3)`:**
   - *CBV:* reduces `(3 - 3)` to `0` first $\rightarrow$ `if 0 == 0 then 1 else 0 * 2` $\rightarrow$ `if True then 1 else 0 * 2` $\rightarrow$ `1`.
   - *CBN:* substitutes `(3 - 3)` unevaluated $\rightarrow$ `if (3 - 3) == 0 then 1 else (3 - 3) * 2` $\rightarrow$ `(==)` demands `3 - 3` $\rightarrow$ `0 == 0` $\rightarrow$ `True` $\rightarrow$ `1`.
3. **Lambda Calculus:**
   $(\lambda x.\, x\, (\lambda y.\, y))\, (\lambda z.\, z\, a) \to_\beta (\lambda z.\, z\, a)\, (\lambda y.\, y) \to_\beta (\lambda y.\, y)\, a \to_\beta a$ (normal form is $a$).

### Q5 — Monads, `State`, and Parsing
*(Using `Parser`, `sat`, `char`, `token`, `nat`, `sepBy` from Day 22 and `State` from Day 23.)*
```haskell
kvList :: Parser [(String, Int)]
kvList = sepBy ((,) <$> token (some (sat isLower)) <* token (char '=') <*> token nat) (token (char ','))

numberLines :: [String] -> [(Int, String)]
numberLines ls = fst (runState (traverse step ls) 1)
  where step line = S (\n -> ((n, line), n + 1))
```

**Alternative Solutions (Direct Recursion, without `map`/`foldBExpr`/`iterate`/`takeWhile`/`State`/`traverse`):**
```haskell
{-# LANGUAGE BangPatterns #-}

caesarRec :: Int -> String -> String
caesarRec _ [] = []
caesarRec shift (c:cs)
  | isLower c = chr (ord 'a' + (ord c - ord 'a' + shift) `mod` 26) : caesarRec shift cs
  | otherwise = c : caesarRec shift cs

varsBRec :: BExpr -> [String]
varsBRec (BVal _)  = []
varsBRec (BVar x)  = [x]
varsBRec (Not e)   = varsBRec e
varsBRec (And l r) = varsBRec l ++ varsBRec r
varsBRec (Or l r)  = varsBRec l ++ varsBRec r

evalBRec :: [(String, Bool)] -> BExpr -> Maybe Bool
evalBRec _   (BVal b)  = Just b
evalBRec env (BVar x)  = lookup x env
evalBRec env (Not e)   = case evalBRec env e of
  Nothing -> Nothing
  Just b  -> Just (not b)
evalBRec env (And l r) = case evalBRec env l of
  Nothing -> Nothing
  Just a  -> case evalBRec env r of
    Nothing -> Nothing
    Just b  -> Just (a && b)
evalBRec env (Or l r) = case evalBRec env l of
  Nothing -> Nothing
  Just a  -> case evalBRec env r of
    Nothing -> Nothing
    Just b  -> Just (a || b)

collatzRec :: Integer -> [Integer]
collatzRec n = n : collatzRec (if even n then n `div` 2 else 3 * n + 1)

longestCollatzRec :: Integer
longestCollatzRec = go 1 1 1
  where
    lenTo1 k
      | k == 1    = 1 :: Int
      | even k    = 1 + lenTo1 (k `div` 2)
      | otherwise = 1 + lenTo1 (3 * k + 1)
    go bestN bestL curr
      | curr > 100 = bestN
      | otherwise  =
          let l = lenTo1 curr
          in if l > bestL then go curr l (curr + 1) else go bestN bestL (curr + 1)

numberLinesRec :: [String] -> [(Int, String)]
numberLinesRec = go 1
  where
    go _  []     = []
    go !i (l:ls) = (i, l) : go (i + 1) ls
```

</details>
