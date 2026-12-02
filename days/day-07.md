[← Previous: Day 06](day-06.md) | [Index](../README.md) | [Next: Day 08 →](day-08.md)

# Day 07 — Defining Typeclasses & Trees in Haskell

- **Phase:** 2 — Typeclasses, Trees, Functors & Zippers
- **Syllabus:** Week 5 (Lectures 13–15, Lab 9–10)
- **Topics:** Defining Classes, Trees in Haskell
- **Target Time:** 1.5–2 hours

---

## 1. Reading Material

- **Course Notes:** Week 5 Lectures 13–15 (Defining Classes, Trees in Haskell) & Lab 9–10.
- **Supplementary Reading (Optional):**
  - *Programming in Haskell* (Hutton): Ch. 8 (Declaring Types and Classes, §§8.4–8.6).
  - *Learn You a Haskell*: Ch. 7 (*Typeclasses 102*).

---

## 2. How It Works

### Defining Typeclasses & Instances
A `class` declares an interface (methods + optional default implementations); an `instance` implements it for a specific type:
```haskell
class Measurable a where
  size :: a -> Int
  isEmpty :: a -> Bool
  isEmpty x = size x == 0   -- default implementation

-- Parameterized / constrained instance
instance Measurable a => Measurable [a] where
  size xs = sum (map size xs)
```
You can also specify **superclass constraints** in a class header:
```haskell
class Eq a => Ordered a where
  lte :: a -> a -> Bool
```

### Trees in Haskell
Common tree shapes you should recognize and write fluently:
```haskell
-- 1. Binary tree with data at leaves only
data LTree a = LLeaf a | LNode (LTree a) (LTree a)
  deriving (Show, Eq)

-- 2. Binary tree with data at internal nodes (e.g., BST)
data Tree a = Empty | Node a (Tree a) (Tree a)
  deriving (Show)

-- 3. Rose tree (arbitrary branching factor)
data Rose a = Rose a [Rose a]
  deriving (Show, Eq)
```
Example manual `Eq` instance (e.g., ignoring structure or implementing standard equality):
```haskell
instance Eq a => Eq (Tree a) where
  Empty        == Empty          = True
  Node x l1 r1 == Node y l2 r2   = x == y && l1 == l2 && r1 == r2
  _            == _              = False
```

### Tree Traversals & BST Operations
- **Preorder:** `x : preorder l ++ preorder r`
- **Inorder:** `inorder l ++ [x] ++ inorder r` (yields sorted list for a valid BST!)
- **Postorder:** `postorder l ++ postorder r ++ [x]`

### Common Pitfalls
- **Missing class constraint on instance:** Writing `instance Eq (Tree a)` instead of `instance Eq a => Eq (Tree a)` causes a compiler error when comparing `x == y`.
- **Infinite recursion in default methods:** In `Eq`, `(/=)` defaults to `not (x == y)` and `(==)` defaults to `not (x /= y)`. You must define at least one!

### Key Tricks for Today's Practice
- **Propagating constraints in instances:** For `Pretty [a]` and `Pretty (Tree a)`, put `Pretty a =>` before the instance head and call `pretty` recursively on subelements.
- **Range-checking `isBST`:** Never check only `l < x < r` at immediate children! Pass `(lo, hi :: Maybe a)` bounds down the tree: going left tightens the upper bound to `Just x`, and going right tightens the lower bound to `Just x`.
- **Balancing `LTree` in one line:** Splitting a list with `splitAt (length xs `div` 2) xs` guarantees the left and right halves differ in length by at most `1` at every recursive split!
- **Rose tree empty-children guard:** `maximum []` throws an exception—give `Rose _ [] = 1` its own base case in `depthRose`.

---

## 3. Practice Questions

> **Starter File:** [Day07.hs](../practise/Day07.hs) | **Run Tests:** `./tests/run_day.sh 07`

0. **Predict Before Running:**
   - Why does `isBST (Node 5 (Node 3 Empty (Node 9 Empty Empty)) Empty)` equal `False` even though `3 < 5` and `3 < 9`?
   - What happens if you write `instance Eq (Tree a)` without `Eq a =>`?
   <details>
   <summary>Prediction Answers</summary>

   - `9` sits in the **left subtree** of `5` (`9 > 5`), violating the global BST invariant!
   - Compile error (`No instance for (Eq a) arising from a use of '=='`).

   </details>

1. **Custom Typeclass:**
   - Define `class Pretty a where pretty :: a -> String`.
   - Write `Pretty` instances for `Bool`, `[a]` (requiring `Pretty a`), and `Tree a` (requiring `Pretty a`, indenting or formatting with parentheses).
2. **Binary Search Tree (BST):**
   - Implement `insertBST :: Ord a => a -> Tree a -> Tree a` and `elemBST :: Ord a => a -> Tree a -> Bool`.
   - Implement `isBST :: Ord a => Tree a -> Bool` (careful: checking only `l < x < r` at immediate children is *wrong*—every value in the left subtree must be `< x`!).
3. **Balanced Trees:**
   - Write `leaves :: LTree a -> Int` and `balanced :: LTree a -> Bool` (difference in leaf counts of left and right subtrees at every node is $\le 1$).
   - Write `balance :: [a] -> LTree a` that converts a non-empty list into a balanced `LTree`.
4. **Rose Trees:** Write `countRose :: Rose a -> Int` and `depthRose :: Rose a -> Int` for `data Rose a = Rose a [Rose a]`.
5. **Debug the Broken Code:** Spot both bugs (one compile/runtime crash, one logic bug):
   ```haskell
   depthBad :: Rose a -> Int
   depthBad (Rose _ cs) = 1 + maximum (map depthBad cs)

   isBSTBad :: Ord a => Tree a -> Bool
   isBSTBad Empty = True
   isBSTBad (Node x l r) = okLeft l && okRight r && isBSTBad l && isBSTBad r
     where
       okLeft Empty        = True
       okLeft (Node y _ _) = y < x
       okRight Empty        = True
       okRight (Node y _ _) = x < y
   ```
   <details>
   <summary>Debug Fix</summary>

   - `depthBad (Rose 1 [])` calls `maximum []` and crashes! Add `depthRose (Rose _ []) = 1`.
   - `isBSTBad` only checks immediate children; pass `(lo, hi :: Maybe a)` bounds downward.

   </details>

- **Edge Cases to Test:** Deep-violation BST (`Node 5 (Node 3 Empty (Node 9 Empty Empty)) Empty`), `Empty` tree in `isBST`, leaf-only `Rose x []`, and odd-length lists in `balance`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> let t = foldr insertBST Empty [4,2,6,1,3,5,7]
> elemBST 5 t
True
> isBST t
True
> isBST (Node 5 (Node 3 Empty (Node 9 Empty Empty)) Empty)
False
```

</details>

<details>
<summary>Solutions</summary>

1. **Custom Typeclass (`Pretty`):**
   ```haskell
   class Pretty a where
     pretty :: a -> String

   instance Pretty Bool where
     pretty True  = "True"
     pretty False = "False"

   instance Pretty a => Pretty [a] where
     pretty xs = "[" ++ go xs ++ "]"
       where
         go []     = ""
         go [y]    = pretty y
         go (y:ys) = pretty y ++ ", " ++ go ys

   instance Pretty a => Pretty (Tree a) where
     pretty Empty        = "."
     pretty (Node x l r) = "(" ++ pretty x ++ " " ++ pretty l ++ " " ++ pretty r ++ ")"
   ```
2. **Binary Search Tree (BST):**
   ```haskell
   insertBST :: Ord a => a -> Tree a -> Tree a
   insertBST x Empty = Node x Empty Empty
   insertBST x (Node y l r)
     | x < y     = Node y (insertBST x l) r
     | x > y     = Node y l (insertBST x r)
     | otherwise = Node y l r

   elemBST :: Ord a => a -> Tree a -> Bool
   elemBST _ Empty = False
   elemBST x (Node y l r)
     | x < y     = elemBST x l
     | x > y     = elemBST x r
     | otherwise = True

   isBST :: Ord a => Tree a -> Bool
   isBST = go Nothing Nothing
     where
       go _  _  Empty = True
       go lo hi (Node x l r) =
         maybe True (< x) lo &&
         maybe True (x <) hi &&
         go lo (Just x) l &&
         go (Just x) hi r
   ```
3. **Balanced Trees (`LTree`):**
   ```haskell
   leaves :: LTree a -> Int
   leaves (LLeaf _)   = 1
   leaves (LNode l r) = leaves l + leaves r

   balanced :: LTree a -> Bool
   balanced (LLeaf _)   = True
   balanced (LNode l r) = abs (leaves l - leaves r) <= 1 && balanced l && balanced r

   balance :: [a] -> LTree a
   balance []  = error "balance: empty list"
   balance [x] = LLeaf x
   balance xs  = LNode (balance ls) (balance rs)
     where (ls, rs) = splitAt (length xs `div` 2) xs
   ```
4. **Rose Trees:**
   ```haskell
   countRose :: Rose a -> Int
   countRose (Rose _ cs) = 1 + sum (map countRose cs)

   depthRose :: Rose a -> Int
   depthRose (Rose _ []) = 1
   depthRose (Rose _ cs) = 1 + maximum (map depthRose cs)
   ```

**Alternative Solutions (Direct Recursion, without `splitAt`/`length`/`sum`/`maximum`/`map`):**
```haskell
splitAlt :: [a] -> ([a], [a])
splitAlt []       = ([], [])
splitAlt [x]      = ([x], [])
splitAlt (x:y:xs) = let (ls, rs) = splitAlt xs in (x:ls, y:rs)

balanceRec :: [a] -> LTree a
balanceRec []  = error "balanceRec: empty list"
balanceRec [x] = LLeaf x
balanceRec xs  = LNode (balanceRec ls) (balanceRec rs)
  where (ls, rs) = splitAlt xs

countRoseRec :: Rose a -> Int
countRoseRec (Rose _ cs) = 1 + sumChildren cs
  where
    sumChildren []     = 0
    sumChildren (r:rs) = countRoseRec r + sumChildren rs

depthRoseRec :: Rose a -> Int
depthRoseRec (Rose _ cs) = 1 + maxDepth cs
  where
    maxDepth []     = 0
    maxDepth (r:rs) = max (depthRoseRec r) (maxDepth rs)
```

</details>
