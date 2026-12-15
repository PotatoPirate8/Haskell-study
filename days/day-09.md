[← Day 08](day-08.md) | [Index](../README.md) | [Day 10 →](day-10.md)

# Day 09 — Defining Typeclasses (`class`, `instance`, `deriving`) & Tree Data Structures

- **Phase:** 2 — Higher-Order Functions, ADTs, Typeclasses, Trees & Zippers
- **Syllabus:** Week 7 (Lectures 19–21)
- **Slides & PDFs:** [Haskell_Lecture_19.pdf](../slides/Week%207%20Lectures/Haskell_Lecture_19.pdf), [Haskell_Lecture_20.pdf](../slides/Week%207%20Lectures/Haskell_Lecture_20.pdf), [Haskell_Lecture_21.pdf](../slides/Week%207%20Lectures/Haskell_Lecture_21.pdf)
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) (§§4.3, 5.2)
- **Target Time:** 2 hours

---

## 1. Reading Material

- **Course Slides:**
  - [Haskell_Lecture_19.pdf](../slides/Week%207%20Lectures/Haskell_Lecture_19.pdf) — `class` definitions, superclass constraints (`Eq a => Ord a`), default methods, `instance` declarations, `deriving` rules and failures.
  - [Haskell_Lecture_20.pdf](../slides/Week%207%20Lectures/Haskell_Lecture_20.pdf) — `BinTree` (`depth`, `size`), Red-Black tree invariants & constructor design (`String` vs `Bool` vs `RedNode`/`BlackNode`, `blackH`).
  - [Haskell_Lecture_21.pdf](../slides/Week%207%20Lectures/Haskell_Lecture_21.pdf) — 5 tree variations (`LTree`, `ITree`, `DTree`, `MTree`, `RTree`) and `countLeaves`.
- **Supplementary Reading (Optional):**
  - *Programming in Haskell* (Hutton, 2nd ed.): Ch. 8 (§§8.4–8.6).
  - *Learn You a Haskell for Great Good!* (LYAH): Ch. 7 (*Derived instances*, *Typeclasses 102*).

---

## 2. How It Works

### Defining Typeclasses (`class`), Superclasses & `instance`
```haskell
class Eq a => MyOrd a where
  leq  :: a -> a -> Bool
  min' :: a -> a -> a
  min' x y = if leq x y then x else y   -- default method implementation
```
- **Superclass constraint (`Eq a =>`):** Every type `a` implementing `MyOrd` must *already* have an `Eq` instance. Multiple constraints use tuple syntax `(Eq a, Show a) => ...`.
- **Default methods:** Any method given a default body in `class` (possibly calling other methods in the same class) need not be rewritten in every `instance`.
- *(Slide typo warning: Lecture 19 p.7 wrote `min, max :: a -> a -> Bool` in its `Ord` snippet; the true signature is `a -> a -> a`!)*

**Implementing an `instance`:**
```haskell
class Pretty a where
  pretty :: a -> String

instance Pretty a => Pretty [a] where
  pretty xs = ...   -- requires Pretty a so elements can be formatted
```

### Automatic `deriving` & Failure Rules
`deriving (Show, Eq, Ord, Enum, Bounded, Read)` generates standard instances automatically:
- **Constructor ordering in `Ord` & `Enum`:** Earlier constructors are smaller (`data Day = Mon | Tue | Wed` gives `Mon < Tue < Wed` and `succ Mon == Tue`).
- **Deriving failure rule:** Every type stored inside every constructor must implement the derived class!
  - `data Doc a = Doc String (a -> a) deriving Eq` **fails to compile** because function types `(a -> a)` have no `Eq` instance.

### Red-Black Trees & Algebraic Constructor Design (`Lecture 20`)
**Red-Black Tree Invariants:**
1. Every node is `Red` or `Black`.
2. Root is `Black`; all leaves are `Black`.
3. A `Red` node has only `Black` children.
4. Every path from any node to a leaf has the same number of `Black` nodes (`blackH`).

**Design Progression (Exam Best Practice):**
1. **Poor (`String` tag):** `data RBTree a = ...` storing `"Red"`/`"Black"` — compiler cannot catch `"Reed"` typos.
2. **Opaque (`Bool` tag):** `True`/`False` allows pattern matching, but meaning is unclear.
3. **Idiomatic (distinct constructors):**
   ```haskell
   data RBTree a = RBLeaf a | RedNode a (RBTree a) (RBTree a) | BlackNode a (RBTree a) (RBTree a)

   blackH :: RBTree a -> Int
   blackH (RBLeaf _)        = 0
   blackH (RedNode _ l r)   = max (blackH l) (blackH r)
   blackH (BlackNode _ l r) = 1 + max (blackH l) (blackH r)
   ```
   *(Slide typo warning: Lecture 20 p.21 wrote `blackH (Leaf _ _) = 0` with two wildcards; `Leaf` takes one field, so it must be `Leaf _`!)*

### Five Tree Variations (`Lecture 21`)
| Variation | Haskell Definition | Where Values Live |
|---|---|---|
| Leaf-labelled | `data LTree a = LLeaf a \| LNode (LTree a) (LTree a)` | Leaves only |
| Internal-labelled | `data Tree a = Empty \| Node a (Tree a) (Tree a)` *(or `ITree a = Leaf \| Node (ITree a) a (ITree a)`)* | Internal nodes only |
| Mixed-labelled | `data DTree a b = DLeaf a \| DNode (DTree a b) b (DTree a b)` | `a` in leaves, `b` in internal nodes (e.g. `DTree Int Char` AST) |
| Rose / Multi-way | `data MTree a = Node a [MTree a]` *(named `Rose a` in `Day07.hs`)* | Every node + list of children |
| Multi-way mixed | `data RTree a b = RLeaf a \| RNode b [RTree a b]` | `a` in leaves, `b` in internal nodes |

*(Slide typo warning: Lecture 21 pp.17–19 copied the `DTree` header `data MTree a b = Leaf a | Node ...` above `MTree` examples; the real rose tree definition is `data MTree a = Node a [MTree a]`.)*

### Key Tricks for Today's Practice
- **Deep BST Trap (`isBST` in `Day07.hs`):** Never check only `x > val l && x < val r`! Consider `Node 5 (Node 3 Empty (Node 9 Empty Empty)) Empty`: `9 > 3` locally, yet `9 > 5` violates the BST invariant! Pass `(lo, hi :: Maybe a)` bounds down the recursion:
  ```haskell
  isBST :: Ord a => Tree a -> Bool
  isBST = go Nothing Nothing
    where
      go _  _  Empty        = True
      go lo hi (Node x l r) =
        maybe True (< x) lo && maybe True (> x) hi
        && go lo (Just x) l && go (Just x) hi r
  ```
- **Balanced `LTree` (`balance` & `balanced` in `Day07.hs`):** Split the list with `splitAt (length xs `div` 2) xs` so left and right leaf counts differ by at most `1`; check `abs (leaves l - leaves r) <= 1 && balanced l && balanced r`.
- **Rose tree depth base case (`depthRose`):** `Rose _ []` has depth `1` (otherwise `maximum []` crashes on an empty child list!).

---

## 3. Practice Questions

> **Starter File:** [Day07.hs](../practise/Day07.hs) | **Run Tests:** `./tests/run_day.sh 07` + Red-Black `blackH` & `DTree` AST drills.

0. **Predict Before Running:** Predict the result or compiler/runtime error of:
   - `data Bad a = Bad (a -> a) deriving Eq`
   - `data Day = Mon | Tue | Wed deriving (Eq, Ord, Enum); Mon < Wed`
   - `isBST (Node 5 (Node 3 Empty (Node 9 Empty Empty)) Empty)`
   - `blackH (BlackNode 10 (RedNode 5 (RBLeaf 1) (RBLeaf 2)) (RBLeaf 20))`
   - `depthRose (Rose 1 [Rose 2 [Rose 4 []]])`
   <details>
   <summary>Prediction Answers</summary>

   - Compile error: `No instance for (Eq (a -> a))` (functions cannot derive `Eq`).
   - `True` (constructor order `Mon < Tue < Wed`).
   - `False` (`9` is in the left subtree of `5`!).
   - `1` (`BlackNode` adds `1`, `RedNode` adds `0`, `RBLeaf` is `0`).
   - `3`.

   </details>

1. **Custom Typeclasses ([Day07.hs](../practise/Day07.hs)):** Implement `Pretty` instances for `Bool`, `[a]` (requiring `Pretty a =>`), and `Tree a` (requiring `Pretty a =>`).
2. **Binary Search Trees ([Day07.hs](../practise/Day07.hs)):** Implement `insertBST`, `elemBST`, and `isBST` (handling the deep-subtree bound check!).
3. **Leaf-Labelled & Rose Trees ([Day07.hs](../practise/Day07.hs)):** Implement `leaves`, `balanced`, `balance :: [a] -> LTree a`, `countRose`, and `depthRose`.
4. **Red-Black `blackH` & `DTree` AST Drills (Scratch File):**
   - Define `RBTree a` with `RBLeaf a | RedNode ... | BlackNode ...` and write `blackH :: RBTree a -> Int`.
   - Define `data DTree a b = DLeaf a | DNode (DTree a b) b (DTree a b)` and write `evalDTree :: DTree Int Char -> Int` supporting `'+'`, `'-'`, `'*'`.
5. **Debug the Broken Code:** Fix all 3 slide-typo / logic bugs below:
   ```haskell
   class Eq a => BadOrd a where
     minBad :: a -> a -> Bool

   data RB a = Leaf a | Red a (RB a) (RB a) | Black a (RB a) (RB a)
   blackHBad (Leaf _ _) = 0
   blackHBad (Red _ l r) = max (blackHBad l) (blackHBad r)
   blackHBad (Black _ l r) = 1 + max (blackHBad l) (blackHBad r)

   data MTree a b = Leaf a | Node (MTree a b) b (MTree a b) -- intended to hold `Node "root" [Node "c1" []]`!
   ```
- **Edge Cases to Test:** `isBST Empty`, `isBST` on the deep `Node 5 (Node 3 Empty (Node 9 ...)) Empty` trap, `leaves (LLeaf 1)`, `balance [1..5]`, `depthRose (Rose 1 [])`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> let t = foldr insertBST Empty [4,2,6,1,3,5,7 :: Int]
> elemBST 5 t
True
> isBST t
True
> isBST (Node 5 (Node 3 Empty (Node 9 Empty Empty)) Empty :: Tree Int)
False
> balanced (balance [1..7 :: Int])
True
> leaves (balance [1..5 :: Int])
5
> countRose (Rose (1 :: Int) [Rose 2 [], Rose 3 []])
3
> depthRose (Rose (1 :: Int) [Rose 2 [Rose 4 []]])
3
> evalDTree (DNode (DNode (DLeaf 3) '+' (DLeaf 4)) '*' (DLeaf 2))
14
```

Run automated tests:
```bash
./tests/run_day.sh 07
# Day07: ALL 11 PASSED
```

</details>

<details>
<summary>Solutions</summary>

```haskell
-- Day07.hs
module Day07 where

import Data.List (intercalate)

data Tree a  = Empty | Node a (Tree a) (Tree a) deriving (Show, Eq)
data LTree a = LLeaf a | LNode (LTree a) (LTree a) deriving (Show, Eq)
data Rose a  = Rose a [Rose a] deriving (Show, Eq)

class Pretty a where
  pretty :: a -> String

instance Pretty Bool where
  pretty True  = "True"
  pretty False = "False"

instance Pretty a => Pretty [a] where
  pretty xs = "[" ++ intercalate ", " (map pretty xs) ++ "]"

instance Pretty a => Pretty (Tree a) where
  pretty Empty        = "."
  pretty (Node x l r) = "(" ++ pretty l ++ " " ++ pretty x ++ " " ++ pretty r ++ ")"

insertBST :: Ord a => a -> Tree a -> Tree a
insertBST x Empty = Node x Empty Empty
insertBST x (Node y l r)
  | x < y     = Node y (insertBST x l) r
  | x > y     = Node y l (insertBST x r)
  | otherwise = Node y l r

elemBST :: Ord a => a -> Tree a -> Bool
elemBST _ Empty = False
elemBST x (Node y l r)
  | x == y    = True
  | x < y     = elemBST x l
  | otherwise = elemBST x r

isBST :: Ord a => Tree a -> Bool
isBST = go Nothing Nothing
  where
    go _  _  Empty = True
    go lo hi (Node x l r) =
      maybe True (< x) lo
      && maybe True (> x) hi
      && go lo (Just x) l
      && go (Just x) hi r

leaves :: LTree a -> Int
leaves (LLeaf _)   = 1
leaves (LNode l r) = leaves l + leaves r

balanced :: LTree a -> Bool
balanced (LLeaf _)   = True
balanced (LNode l r) = abs (leaves l - leaves r) <= 1 && balanced l && balanced r

balance :: [a] -> LTree a
balance []  = error "balance: empty list"
balance [x] = LLeaf x
balance xs  = LNode (balance left) (balance right)
  where
    (left, right) = splitAt (length xs `div` 2) xs

countRose :: Rose a -> Int
countRose (Rose _ cs) = 1 + sum (map countRose cs)

depthRose :: Rose a -> Int
depthRose (Rose _ []) = 1
depthRose (Rose _ cs) = 1 + maximum (map depthRose cs)
```

**Red-Black, `DTree` & Debug Fixes:**
```haskell
data RBTree a
  = RBLeaf a
  | RedNode a (RBTree a) (RBTree a)
  | BlackNode a (RBTree a) (RBTree a)
  deriving (Show, Eq)

blackH :: RBTree a -> Int
blackH (RBLeaf _)        = 0
blackH (RedNode _ l r)   = max (blackH l) (blackH r)
blackH (BlackNode _ l r) = 1 + max (blackH l) (blackH r)

data DTree a b = DLeaf a | DNode (DTree a b) b (DTree a b) deriving (Show, Eq)

evalDTree :: DTree Int Char -> Int
evalDTree (DLeaf n)        = n
evalDTree (DNode l '+' r)  = evalDTree l + evalDTree r
evalDTree (DNode l '-' r)  = evalDTree l - evalDTree r
evalDTree (DNode l '*' r)  = evalDTree l * evalDTree r
evalDTree (DNode _ op _)   = error ("Unknown operator: " ++ [op])

-- Debug fixes:
-- 1. minFixed :: a -> a -> a
-- 2. blackHFixed (Leaf _) = 0
-- 3. data MTree a = Node a [MTree a]
```

</details>
