[← Previous: Day 10](day-10.md) | [Index](../README.md) | [Next: Day 12 →](day-12.md)

# Day 11 — Checkpoint 1: Assessment 1 Timed Drill (Weeks 1–5)

- **Phase:** 2 — Typeclasses, Trees, Functors & Zippers
- **Syllabus:** Review of Weeks 1–5 (Assessment 1 scope)
- **Target Time:** 90 minutes (60 min timed coding + 30 min review)

---

## 1. Reading Material

- Review your notes and solutions from [Day 01](day-01.md) through [Day 10](day-10.md).
- Re-read Lab 3–10 exercises you found slow or needed hints for.

---

## 2. How It Works — Checkpoint Protocol

Treat today like a real **60-minute computer-aided mini-exam**:
1. Create a fresh file `Checkpoint1.hs` with `:set -Wall` in GHCi.
2. Close all notes and previous solutions.
3. Set a 60-minute timer and complete all 5 tasks below.
4. Spend 30 minutes testing edge cases, fixing warnings, and revisiting any weak topic before moving to Phase 3.

### Key Tricks for Today's Practice
- **`span (== x) xs` for `runs`:** `span` peels off the leading run of `x`s and returns the remaining tail in one pass—no need to accumulate or reverse.
- **Triples with `zip3`:** Pair `xs`, `drop 1 xs`, and `drop 2 xs` in `zip3` so `[b | (a, b, c) <- ..., b > a && b > c]` safely returns `[]` on lists of length $< 3$.
- **`partitionF` via `foldr`:** Return a pair `([a], [a])` with base `([], [])`, prepending `x` to the first list when `p x` holds and to the second otherwise.
- **`hasPathSum` needs top-down state:** `foldTree` merges bottom-up results, whereas checking root-to-leaf path sums needs the *remaining* target `target - x` passed downward (or `foldTree` returning a function `Int -> Bool`, though direct recursion is far clearer!).
- **Chaining `updateAtPath`:** Walk `'L'`/`'R'` with `goLeft`/`goRight` inside `Maybe` (`>>=`), then apply `fst . topMost . modify f` via `fmap` (`<$>`).

---

## 3. Practice Questions (60-Minute Timed Set)

> **Starter File:** [Day11.hs](../practise/Day11.hs) | **Run Tests:** `./tests/run_day.sh 11` | **Log Score:** [ERROR_LOG.md](../ERROR_LOG.md)
>
> **Suggested Scoring Rubric (100 Marks):** Task 1 (15) + Task 2 (15) + Task 3 (20) + Task 4 (25) + Task 5 (25). Deduct 5 marks if `:set -Wall` emits warnings or edge cases (`[]`, `Empty`, invalid paths) crash.

### Task 1 — List Comprehensions & `zip` (10 mins)
Write `runs :: Eq a => [a] -> [[a]]` (groups consecutive equal elements, like `Data.List.group`) and `localMaxima :: Ord a => [a] -> [a]` (returns elements strictly greater than both immediate neighbors, using `zip3`).

### Task 2 — Tail Recursion & `foldr` (10 mins)
- Write a tail-recursive `countWhereTR :: (a -> Bool) -> [a] -> Int`.
- Write `splitOn :: Eq a => a -> [a] -> ([a], [a])` or `partitionF :: (a -> Bool) -> [a] -> ([a], [a])` using `foldr` (no explicit recursion).

### Task 3 — Custom Typeclass & Recursive Type (12 mins)
Given:
```haskell
data Expr a = Lit Int | Var a | Add (Expr a) (Expr a) | Neg (Expr a)
```
1. Write a `Functor` instance for `Expr` manually.
2. Write `foldExpr` for `Expr` and use it to define `countVars :: Expr a -> Int`.

### Task 4 — Binary Trees & HOFs (14 mins)
Given `data Tree a = Empty | Node a (Tree a) (Tree a)`:
1. Write `foldTree :: (a -> b -> b -> b) -> b -> Tree a -> b`.
2. Using `foldTree`, write `treeToList :: Tree a -> [a]` (inorder) and `hasPathSum :: Int -> Tree Int -> Bool` (Wait: check whether `hasPathSum` needs top-down state—write it directly or explain why passing remaining sum top-down works better!).

### Task 5 — Tree Zipper (14 mins)
Implement `goLeft`, `goRight`, `goUp`, `modify`, and `topMost` for `Tree a`, then write:
```haskell
updateAtPath :: [Char] -> (a -> a) -> Tree a -> Maybe (Tree a)
-- 'L' moves left, 'R' moves right; applies f at the target node and returns the full updated tree.
```

- **Edge Cases to Test:** Empty lists in `runs ""` and `localMaxima [1,2]`, negative-sum paths vs non-leaf stops (`hasPathSum 3 (Node 1 (Node 2 (Node 3 Empty Empty) Empty) Empty) == False` if leaf-required), and invalid path `"LL"` returning `Nothing`.

<details>
<summary>Self-Grading Checklist & Test Cases</summary>

```ghci
> localMaxima [2, 9, 5, 6, 1]
[9,6]
> partitionF even [1..6]
([2,4,6],[1,3,5])
> countVars (Add (Var "x") (Neg (Var "y")))
2
> updateAtPath "LR" (*10) (Node 1 (Node 2 Empty (Node 3 Empty Empty)) Empty)
Just (Node 1 (Node 2 Empty (Node 30 Empty Empty)) Empty)
```
- [ ] Zero `-Wall` warnings (no missing patterns, no unused bindings).
- [ ] All edge cases (`[]`, `Empty`, invalid paths like `"LL"` on a leaf) handled without runtime exceptions.

</details>

<details>
<summary>Solutions</summary>

1. **Task 1 — List Comprehensions & `zip`:**
   ```haskell
   runs :: Eq a => [a] -> [[a]]
   runs []     = []
   runs (x:xs) = (x : ys) : runs zs
     where (ys, zs) = span (== x) xs

   localMaxima :: Ord a => [a] -> [a]
   localMaxima xs = [b | (a, b, c) <- zip3 xs (drop 1 xs) (drop 2 xs), b > a && b > c]
   ```
2. **Task 2 — Tail Recursion & `foldr`:**
   ```haskell
   {-# LANGUAGE BangPatterns #-}

   countWhereTR :: (a -> Bool) -> [a] -> Int
   countWhereTR p = go 0
     where
       go !acc []     = acc
       go !acc (x:xs) = go (if p x then acc + 1 else acc) xs

   partitionF :: (a -> Bool) -> [a] -> ([a], [a])
   partitionF p = foldr (\x (ts, fs) -> if p x then (x:ts, fs) else (ts, x:fs)) ([], [])
   ```
3. **Task 3 — Custom Typeclass & Recursive Type:**
   ```haskell
   data Expr a = Lit Int | Var a | Add (Expr a) (Expr a) | Neg (Expr a)
     deriving (Show, Eq)

   instance Functor Expr where
     fmap _ (Lit n)   = Lit n
     fmap f (Var x)   = Var (f x)
     fmap f (Add l r) = Add (fmap f l) (fmap f r)
     fmap f (Neg e)   = Neg (fmap f e)

   foldExpr :: (Int -> b) -> (a -> b) -> (b -> b -> b) -> (b -> b -> b) -> Expr a -> b
   foldExpr fLit fVar fAdd fNeg = go
     where
       go (Lit n)   = fLit n
       go (Var x)   = fVar x
       go (Add l r) = fAdd (go l) (go r)
       go (Neg e)   = fNeg (go e)

   countVars :: Expr a -> Int
   countVars = foldExpr (const 0) (const 1) (+) id
   ```
4. **Task 4 — Binary Trees & HOFs:**
   ```haskell
   data Tree a = Empty | Node a (Tree a) (Tree a) deriving (Show, Eq)

   foldTree :: (a -> b -> b -> b) -> b -> Tree a -> b
   foldTree _ v Empty        = v
   foldTree f v (Node x l r) = f x (foldTree f v l) (foldTree f v r)

   treeToList :: Tree a -> [a]
   treeToList = foldTree (\x l r -> l ++ [x] ++ r) []

   -- Direct top-down recursion is clearer because remaining sum flows downward:
   hasPathSum :: Int -> Tree Int -> Bool
   hasPathSum _ Empty                     = False
   hasPathSum target (Node x Empty Empty) = target == x
   hasPathSum target (Node x l r)         =
     hasPathSum (target - x) l || hasPathSum (target - x) r
   ```
5. **Task 5 — Tree Zipper:**
   ```haskell
   updateAtPath :: [Char] -> (a -> a) -> Tree a -> Maybe (Tree a)
   updateAtPath path f tree = fst . topMost . modify f <$> walk path (tree, [])
     where
       walk []       z = Just z
       walk ('L':ds) z = goLeft z >>= walk ds
       walk ('R':ds) z = goRight z >>= walk ds
       walk _        _ = Nothing
   ```

**Alternative Solutions (Direct Recursion, without `span`/`zip3`/`foldr`/`foldExpr`/`foldTree`/`>>=`/`<$>`):**
```haskell
runsRec :: Eq a => [a] -> [[a]]
runsRec []     = []
runsRec (x:xs) = go x [x] xs
  where
    go _   grp [] = [grp]
    go cur grp (y:ys)
      | y == cur  = go cur (y : grp) ys
      | otherwise = grp : go y [y] ys

localMaximaRec :: Ord a => [a] -> [a]
localMaximaRec (a:b:c:rest)
  | b > a && b > c = b : localMaximaRec (b:c:rest)
  | otherwise      = localMaximaRec (b:c:rest)
localMaximaRec _   = []

partitionRec :: (a -> Bool) -> [a] -> ([a], [a])
partitionRec _ [] = ([], [])
partitionRec p (x:xs)
  | p x       = (x : ts, fs)
  | otherwise = (ts, x : fs)
  where (ts, fs) = partitionRec p xs

countVarsRec :: Expr a -> Int
countVarsRec (Lit _)   = 0
countVarsRec (Var _)   = 1
countVarsRec (Add l r) = countVarsRec l + countVarsRec r
countVarsRec (Neg e)   = countVarsRec e

treeToListRec :: Tree a -> [a]
treeToListRec Empty        = []
treeToListRec (Node x l r) = treeToListRec l ++ [x] ++ treeToListRec r

updateAtPathRec :: [Char] -> (a -> a) -> Tree a -> Maybe (Tree a)
updateAtPathRec path f tree = walk path (tree, [])
  where
    walk [] (Node x l r, bs) = Just (fst (topMost (Node (f x) l r, bs)))
    walk [] (Empty, _)       = Nothing
    walk ('L':ds) z = case goLeft z of
      Nothing -> Nothing
      Just z' -> walk ds z'
    walk ('R':ds) z = case goRight z of
      Nothing -> Nothing
      Just z' -> walk ds z'
    walk _ _ = Nothing
```

</details>
