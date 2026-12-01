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

---

## 3. Practice Questions (60-Minute Timed Set)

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
