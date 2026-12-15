[← Day 11](day-11.md) | [Index](../README.md) | [Day 13 →](day-13.md)

# Day 12 — Checkpoint 1: Weeks 1–8 Integration Timed Drill

- **Phase:** 2 — Higher-Order Functions, ADTs, Typeclasses, Trees & Zippers
- **Syllabus:** Weeks 1–8 Integration (`Lectures 1–23`, `Labs 1–4 & 6`)
- **Slides & PDFs:** Week 1–8 Review ([Lec 13](../slides/Week%205%20Lectures/Haskell_Lecture_13.pdf)–[Lec 23](../slides/Week%208%20Lectures/Haskell_Lecture_23.pdf), [Lab 4](../slides/Week%204%20Lectures/Week_4_Lab_4.pdf), [Lab 6](../slides/Week%206%20Lectures/Week_6_Lab_6.pdf))
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) (§§1–7.3)
- **Target Time:** 90 minutes (60 min timed coding + 30 min review & error logging)

---

## 1. Reading Material

- Review your notes and weak spots from [Day 01](day-01.md) through [Day 11](day-11.md).
- Skim [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) §§1–7.3 before starting the timer, then **close all notes** for the 60-minute timed block.

---

## 2. How It Works — Checkpoint Protocol

Treat today as a realistic **closed-book 90-minute midterm simulation**:
1. **Before starting:** Open GHCi with `:set -Wall` (or run `ghc -Wall -Werror -fno-code practise/Day11.hs`).
2. **60-Minute Timed Coding:** Complete all 5 tasks in [Day11.hs](../practise/Day11.hs) without looking at previous solutions.
3. **30-Minute Verification & Triage:** Run `./tests/run_day.sh 11`, inspect edge cases (`[]`, `Empty`, non-leaf stops, invalid Zipper paths), and log every mistake or slow spot in [ERROR_LOG.md](../ERROR_LOG.md).

### Key Tricks & Pitfalls
- **`span (== x) xs` for `runs`:** `span` peels off the maximal prefix matching `== x` and returns `(prefix, rest)` in one pass—no accumulator or `reverse` needed.
- **Sliding triples with `zip3`:** `zip3 xs (drop 1 xs) (drop 2 xs)` yields every adjacent triple `(a, b, c)` and safely evaluates to `[]` for lists of length $< 3$ (no partial `tail` crash!).
- **Strict accumulator in `countWhereTR`:** Tail recursion avoids pending stack frames, and using `BangPatterns` (`!acc`) or `($!)` prevents building a heap chain of `+ 1` thunks.
- **`partitionF` via `foldr`:** Use `foldr` with `([], [])`, prepending `x` to the first list when `p x` holds and to the second otherwise—preserves original element order.
- **`Day11.hs` `foldExpr` Signature Quirk:** Look closely at line 20 of [practise/Day11.hs](../practise/Day11.hs):
  ```haskell
  foldExpr :: (Int -> b) -> (a -> b) -> (b -> b -> b) -> (b -> b -> b) -> Expr a -> b
  ```
  Notice the 4th parameter (`fNeg`) has type `(b -> b -> b)` instead of `(b -> b)` in the starter stub! Because we do not alter starter signatures, pass `go e` twice in `foldExpr` (`go (Neg e) = fNeg (go e) (go e)`) and pass `const` as `fNeg` in `countVars = foldExpr (const 0) (const 1) (+) const` (since `const r _ = r`).
- **`hasPathSum` needs top-down state + leaf check:** `foldTree` merges bottom-up results, whereas `hasPathSum` passes `target - x` **downward** and must return `True` **only at a leaf** (`Node x Empty Empty` where `target == x`), NOT at an internal node that happens to have `Empty` on one side!
- **`updateAtPath` on `Empty`:** Even if `goLeft`/`goRight` lands on `Empty`, `updateAtPath` must return `Nothing` because there is no node value at `Empty` to update! Check `case z of (Empty, _) -> Nothing` before calling `modify`.

---

## 3. Practice Questions

> **Starter File:** [Day11.hs](../practise/Day11.hs) | **Run Tests:** `./tests/run_day.sh 11` (**Direct Match**) | **Log Errors:** [ERROR_LOG.md](../ERROR_LOG.md)

0. **Predict Before Running:** Without opening GHCi, predict the result of:
   - `runs ""` vs `runs "aaabbc"`
   - `localMaxima [2, 9, 5, 6, 1]` vs `localMaxima [1, 2]`
   - `treeToList (Node 1 (Node 2 Empty (Node 3 Empty Empty)) Empty)` (inorder!)
   - `hasPathSum 3 (Node 1 (Node 2 Empty (Node 3 Empty Empty)) Empty)`
   <details>
   <summary>Prediction Answers</summary>

   - `runs ""` $\rightarrow$ `[]`; `runs "aaabbc"` $\rightarrow$ `["aaa","bb","c"]`.
   - `localMaxima [2, 9, 5, 6, 1]` $\rightarrow$ `[9, 6]`; `localMaxima [1, 2]` $\rightarrow$ `[]`.
   - `[2, 3, 1]` (inorder of left subtree `Node 2 Empty (Node 3 ...)` is `[2, 3]`, then root `1`, then right `[]`).
   - `False` (`Node 2 Empty (Node 3 Empty Empty)` is **not** a leaf because its right child is non-empty; the only root-to-leaf path has sum `1 + 2 + 3 = 6`).

   </details>

1. **Task 1 — List Processing & `zip` (10 mins):** Implement `runs :: Eq a => [a] -> [[a]]` and `localMaxima :: Ord a => [a] -> [a]`.
2. **Task 2 — Tail Recursion & `foldr` (10 mins):** Implement `countWhereTR :: (a -> Bool) -> [a] -> Int` (tail-recursive) and `partitionF :: (a -> Bool) -> [a] -> ([a], [a])` using `foldr` (no explicit recursion).
3. **Task 3 — `Functor` & AST Fold (12 mins):** For `data Expr a = Lit Int | Var a | Add (Expr a) (Expr a) | Neg (Expr a)`, write `instance Functor Expr`, `foldExpr` (respecting the `Day11.hs` signature), and `countVars :: Expr a -> Int`.
4. **Task 4 — Binary Tree Folds & Paths (14 mins):** For `data Tree a = Empty | Node a (Tree a) (Tree a)`, write `foldTree :: (a -> b -> b -> b) -> b -> Tree a -> b`, `treeToList :: Tree a -> [a]` (inorder via `foldTree`), and `hasPathSum :: Int -> Tree Int -> Bool`.
5. **Task 5 — Tree Zipper Update (14 mins):** Implement `goLeft`, `goRight`, `goUp`, `modify`, `topMost`, and `updateAtPath :: [Char] -> (a -> a) -> Tree a -> Maybe (Tree a)` (`'L'` goes left, `'R'` goes right, fails with `Nothing` on invalid characters, missing nodes, or landing on `Empty`).
6. **Debug the Broken Code:** Find and fix all 3 bugs in this checkpoint attempt:
   ```haskell
   hasPathSumBad :: Int -> Tree Int -> Bool
   hasPathSumBad target Empty        = target == 0
   hasPathSumBad target (Node x l r) =
     hasPathSumBad (target - x) l || hasPathSumBad (target - x) r

   updateAtBad :: [Char] -> (a -> a) -> Tree a -> Maybe (Tree a)
   updateAtBad path f tree = fst . topMost . modify f <$> walk path (tree, [])
     where
       walk []       z = Just z
       walk ('L':ds) z = goLeft z >>= walk ds
       walk ('R':ds) z = goRight z >>= walk ds
       walk _        _ = Nothing
   ```
- **Edge Cases to Test:** `runs ""`, `localMaxima [1,2]`, `countWhereTR (> 10) []`, `hasPathSum 0 Empty` (must be `False`!), `hasPathSum 3` on `Node 1 (Node 2 Empty (Node 3 Empty Empty)) Empty` (must be `False`!), and `updateAtPath "LL" (*10)` landing on `Empty` (must return `Nothing`!).

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> :l practise/Day11.hs
> runs "aaabbc"
["aaa","bb","c"]
> localMaxima [2,9,5,6,1]
[9,6]
> partitionF even [1..6]
([2,4,6],[1,3,5])
> fmap (++ "!") (Add (Var "x") (Lit 1))
Add (Var "x!") (Lit 1)
> let t = Node (1 :: Int) (Node 2 Empty (Node 3 Empty Empty)) Empty
> treeToList t
[2,3,1]
> (hasPathSum 6 t, hasPathSum 3 t)
(True,False)
> updateAtPath "LR" (*10) t
Just (Node 1 (Node 2 Empty (Node 30 Empty Empty)) Empty)
> updateAtPath "LL" (*10) t
Nothing
```

</details>

<details>
<summary>Solutions</summary>

1. **Task 1:**
   ```haskell
   runs :: Eq a => [a] -> [[a]]
   runs []     = []
   runs (x:xs) = (x : ys) : runs zs
     where (ys, zs) = span (== x) xs

   localMaxima :: Ord a => [a] -> [a]
   localMaxima xs = [b | (a, b, c) <- zip3 xs (drop 1 xs) (drop 2 xs), b > a && b > c]
   ```
2. **Task 2:**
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
3. **Task 3:**
   ```haskell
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
       go (Neg e)   = fNeg (go e) (go e)

   countVars :: Expr a -> Int
   countVars = foldExpr (const 0) (const 1) (+) const
   ```
4. **Task 4:**
   ```haskell
   foldTree :: (a -> b -> b -> b) -> b -> Tree a -> b
   foldTree _ v Empty        = v
   foldTree f v (Node x l r) = f x (foldTree f v l) (foldTree f v r)

   treeToList :: Tree a -> [a]
   treeToList = foldTree (\x l r -> l ++ [x] ++ r) []

   hasPathSum :: Int -> Tree Int -> Bool
   hasPathSum _ Empty                     = False
   hasPathSum target (Node x Empty Empty) = target == x
   hasPathSum target (Node x l r)         =
     hasPathSum (target - x) l || hasPathSum (target - x) r
   ```
5. **Task 5:**
   ```haskell
   goLeft :: Zipper a -> Maybe (Zipper a)
   goLeft (Empty, _)       = Nothing
   goLeft (Node x l r, bs) = Just (l, LeftCrumb x r : bs)

   goRight :: Zipper a -> Maybe (Zipper a)
   goRight (Empty, _)       = Nothing
   goRight (Node x l r, bs) = Just (r, RightCrumb x l : bs)

   goUp :: Zipper a -> Maybe (Zipper a)
   goUp (_, [])                  = Nothing
   goUp (t, LeftCrumb x r : bs)  = Just (Node x t r, bs)
   goUp (t, RightCrumb x l : bs) = Just (Node x l t, bs)

   modify :: (a -> a) -> Zipper a -> Zipper a
   modify _ (Empty, bs)      = (Empty, bs)
   modify f (Node x l r, bs) = (Node (f x) l r, bs)

   topMost :: Zipper a -> Zipper a
   topMost z@(_, []) = z
   topMost z         = maybe z topMost (goUp z)

   updateAtPath :: [Char] -> (a -> a) -> Tree a -> Maybe (Tree a)
   updateAtPath path f tree = do
     z <- walk path (tree, [])
     case z of
       (Empty, _) -> Nothing
       _          -> Just (fst (topMost (modify f z)))
     where
       walk []       z = Just z
       walk ('L':ds) z = goLeft z >>= walk ds
       walk ('R':ds) z = goRight z >>= walk ds
       walk _        _ = Nothing
   ```
6. **Debug Fixes:**
   - `hasPathSumBad` treats `Empty` as a valid root-to-leaf termination (`target == 0`), which fails for `hasPathSum 0 Empty` AND lets a non-leaf node `Node 2 Empty (Node 3 Empty Empty)` match `Empty` on its left side! Fix by checking `Empty -> False` and matching `Node x Empty Empty` explicitly.
   - `updateAtBad` returns `Just tree` unchanged when `walk` stops on `(Empty, bs)` instead of `Nothing`. Fix by rejecting `(Empty, _)` after `walk`.

</details>
