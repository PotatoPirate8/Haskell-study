[← Day 10](day-10.md) | [Index](../README.md) | [Day 12 →](day-12.md)

# Day 11 — Zippers: Navigating & Updating Immutable Trees

- **Phase:** 2 — Higher-Order Functions, ADTs, Typeclasses, Trees & Zippers
- **Syllabus:** Week 8 (`Haskell_Lecture_23.pdf`)
- **Slides & PDFs:** [Haskell_Lecture_23.pdf](../slides/Week%208%20Lectures/Haskell_Lecture_23.pdf)
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) (§7.3)
- **Target Time:** 1.5–2 hours

---

## 1. Reading Material

- **Course Notes:** [Haskell_Lecture_23.pdf](../slides/Week%208%20Lectures/Haskell_Lecture_23.pdf) (*Zippers: Navigating and Updating Trees Without Pointers*).
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md §7.3](../SYNTAX_AND_TECHNIQUES.md#73-zippers-w8-l23).
- **Supplementary Reading (Optional):**
  - *Learn You a Haskell for Great Good!* (LYAH): Ch. 14 (*Zippers*).

---

## 2. How It Works

### Why Zippers? Immutability Without Pointers
In imperative languages (C/Java), a tree node can hold a mutable `parent` pointer, making local edits $O(1)$ once you hold a reference. In Haskell:
- All values are **immutable**—there are no memory addresses, object identities, or `parent` pointers.
- Updating a node deep inside a tree conceptually requires rebuilding the path back to the root.
- If we try to track a position using only directions from the root:
  ```haskell
  data Tree a = Leaf | Node a (Tree a) (Tree a)
  data Direction = L | R
  type Directions = [Direction]

  elemAt :: Directions -> Tree a -> a
  elemAt (L:ds) (Node _ l _) = elemAt ds l
  elemAt (R:ds) (Node _ _ r) = elemAt ds r
  elemAt []     (Node x _ _) = x
  ```
  `elemAt` finds a value, **but discards the rest of the tree**, so you cannot rebuild the modified tree.
- Even storing a naive trail `type Trail = [Direction]` with `goLeft (Node _ l _, ts) = (l, L:ts)` fails: when you go left, you **lose the parent's value and the right sibling subtree**, making `goUp` impossible!

### The Complete Zipper: Focus + Breadcrumb Trail
A **Zipper** pairs the **currently focused subtree** with a **trail of breadcrumbs** (stored in reverse order, most recent step at the head like a stack). Each breadcrumb records:
1. Which branch we took (`L` or `R`),
2. The **parent's value**, and
3. The **unvisited sibling subtree**.

```haskell
data Tree a      = Leaf | Node a (Tree a) (Tree a) deriving (Show, Eq)
data Direction a = L a (Tree a) | R a (Tree a)     deriving (Show, Eq)
type Trail a     = [Direction a]
type Zipper a    = (Tree a, Trail a)
```
- `L x r`: we stepped **left**; the parent held `x`, and the unvisited **right** sibling was `r`.
- `R x l`: we stepped **right**; the parent held `x`, and the unvisited **left** sibling was `l`.

```haskell
goLeft :: Zipper a -> Zipper a
goLeft (Node x l r, ts) = (l, L x r : ts)

goRight :: Zipper a -> Zipper a
goRight (Node x l r, ts) = (r, R x l : ts)

goUp :: Zipper a -> Zipper a
goUp (t, L x r : ts) = (Node x t r, ts)
goUp (t, R x l : ts) = (Node x l t, ts)
```

### Backwards Application `(:-)` for Readable Navigation
Chaining `goRight (goLeft (goLeft (t, [])))` reads right-to-left. Lecture 23 introduces a custom left-to-right operator `(:-)`:
```haskell
(:-) :: a -> (a -> b) -> b
x :- f = f x
infixl 1 :-

-- Usage:
-- (t, []) :- goLeft :- goLeft :- goRight
```

### Making Zipper Operations Total (`Maybe (Zipper a)`) & Editing
The lecture's `goLeft`, `goRight`, and `goUp` are **partial** (they crash on `Leaf` when stepping down, or `[]` when stepping up from the root). Production and exam-safe code wraps navigation in `Maybe`:

```haskell
safeLeft :: Zipper a -> Maybe (Zipper a)
safeLeft (Leaf, _)        = Nothing
safeLeft (Node x l r, ts) = Just (l, L x r : ts)

safeRight :: Zipper a -> Maybe (Zipper a)
safeRight (Leaf, _)        = Nothing
safeRight (Node x l r, ts) = Just (r, R x l : ts)

safeUp :: Zipper a -> Maybe (Zipper a)
safeUp (_, [])            = Nothing
safeUp (t, L x r : ts)    = Just (Node x t r, ts)
safeUp (t, R x l : ts)    = Just (Node x l t, ts)
```
Once focused on a subtree `(focused, ts)`:
- **`modify f`**: transforms the root value at the focus in $O(1)$.
- **`attach newSubtree`**: replaces the entire focused subtree in $O(1)$.
- **`topMost`**: repeats `goUp` until the trail is `[]`, rebuilding only the ancestors along the trail in $O(\text{depth})$ time (sharing all unvisited sibling subtrees without copying them!).

### Complexity
| Operation | Time | Space Allocated |
|---|---|---|
| `goLeft` / `goRight` / `goUp` | $O(1)$ | 1 breadcrumb or 1 `Node` |
| `modify` / `attach` at focus | $O(1)$ | 1 node |
| `topMost` (rebuild to root) | $O(\text{depth})$ | $O(\text{depth})$ new spine nodes |

### Key Tricks & Pitfalls
- **Slide Typo Warning (Lecture 23, p. 16):** The slide example takes `t = Node 1 (Node 2 Leaf Leaf) (Node 3 Leaf Leaf)` and writes `L 5 (Node 3 Leaf Leaf)` in the result of `goLeft (t, [])`. The actual parent value is `1`, so the true result is `(Node 2 Leaf Leaf, [L 1 (Node 3 Leaf Leaf)])`.
- **Naming Bridge (`Lecture 23` vs `practise/Day10.hs`):**
  - Lecture 23 uses `Leaf`, `L` / `R`, `Direction a`, and `Trail a`.
  - `practise/Day10.hs` uses `Empty`, `LeftCrumb` / `RightCrumb`, `Crumb a`, and `Breadcrumbs a`, plus `ListZipper a = ([a], [a])` and `RoseZipper a`. The mechanics are identical.
- **`ListZipper` left-context reversal:** In `type ListZipper a = ([a], [a])`, the first list stores elements to the left **in reverse order** so `goForward`/`goBack` are both $O(1)$ `(:)` / uncons operations, and `toListZ (bs, fs) = reverse bs ++ fs`.
- **Empty `Trail` on `goUp`:** Always check `(_, []) -> Nothing` in safe `goUp` so `-Wall` reports zero non-exhaustive pattern warnings.

---

## 3. Practice Questions

> **Starter File:** [Day10.hs](../practise/Day10.hs) | **Run Tests:** `./tests/run_day.sh 10` (**Direct Match**)

0. **Predict Before Running:** Without opening GHCi, predict the result/type of:
   - Given `t = Node 1 (Node 2 Leaf Leaf) (Node 3 Leaf Leaf)`: what is `goLeft (t, [])`?
   - What does `fst (topMost (modify (*10) (goUp (attach Leaf (goLeft (t, []))))))` evaluate to?
   - For `ListZipper` `([2, 1], [3, 4])`, what is `toListZ ([2, 1], [3, 4])`?
   - Why does `RoseCrumb a [Rose a] [Rose a]` need **two** lists of siblings?
   <details>
   <summary>Prediction Answers</summary>

   - `(Node 2 Leaf Leaf, [L 1 (Node 3 Leaf Leaf)])`.
   - `attach Leaf` replaces `Node 2 Leaf Leaf` with `Leaf`; `goUp` rebuilds `Node 1 Leaf (Node 3 Leaf Leaf)`; `modify (*10)` multiplies the root `1` by `10` $\rightarrow$ `Node 10 Leaf (Node 3 Leaf Leaf)`.
   - `reverse [2, 1] ++ [3, 4]` $\rightarrow$ `[1, 2, 3, 4]`.
   - A rose tree node has arbitrarily many children, so stepping down to child $i$ requires storing both the **left siblings** (in reverse order for $O(1)$ movement) and the **right siblings**.

   </details>

1. **List Zippers (`Day10.hs`):** Implement `fromListZ`, `toListZ`, `goForward`, `goBack`, `replaceHead`, and `insertAt` for `type ListZipper a = ([a], [a])`.
2. **Total Binary Tree Zipper (`Day10.hs`):** Implement `goLeft`, `goRight`, `goUp`, `attach`, `modify`, `topMost`, `followPath :: [Dir] -> Zipper a -> Maybe (Zipper a)`, and `findNode :: Eq a => a -> Tree a -> Maybe (Zipper a)` (DFS returning the zipper focused at the first matching node).
3. **Rose Tree Zipper (`Day10.hs`):** Implement `goDownFirst`, `goRightSibling`, and `goUpRose` for `data Rose a = Rose a [Rose a]`. Remember left siblings in `RoseCrumb p ls rs` are reversed so moving right is $O(1)$!
4. **Custom `(:-)` Pipeline (Self-Contained):** Define `(:-)` and test chaining `safeLeft` / `safeRight` with `(>>=)` on a 3-level tree, modifying the leaf value, and zipping back up with `topMost`.
5. **Debug the Broken Code:** Load this broken Zipper snippet with `:set -Wall` and fix both the logic bug and non-exhaustive pattern warnings:
   ```haskell
   data Tree a = Empty | Node a (Tree a) (Tree a) deriving (Show, Eq)
   data Crumb a = LeftCrumb a (Tree a) | RightCrumb a (Tree a) deriving (Show, Eq)
   type Zipper a = (Tree a, [Crumb a])

   goUpBroken :: Zipper a -> Maybe (Zipper a)
   goUpBroken (t, LeftCrumb x r : bs)  = Just (Node x r t, bs)
   goUpBroken (t, RightCrumb x l : bs) = Just (Node x l t, bs)
   ```
- **Edge Cases to Test:** Calling `goUp` at the root `(t, [])`; calling `goLeft`/`goRight` on `Empty`; `followPath []` vs invalid path `[L, R, L]`; `findNode` on a missing value; `goRightSibling` on the rightmost child; `replaceHead` on `([1], [])`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> :l practise/Day10.hs
> let t = Node (1 :: Int) (Node 2 (Node 4 Empty Empty) Empty) (Node 3 Empty Empty)
> fmap (fst . topMost . modify (*100)) (Just (t, []) >>= goLeft >>= goLeft)
Just (Node 1 (Node 2 (Node 400 Empty Empty) Empty) (Node 3 Empty Empty))
> goUp (t, [])
Nothing
> fmap fst (findNode 4 t)
Just (Node 4 Empty Empty)
> toListZ (insertAt 9 (fromListZ [1, 2 :: Int]))
[9,1,2]
```

</details>

<details>
<summary>Solutions</summary>

1. **List Zipper (`Day10.hs`):**
   ```haskell
   fromListZ :: [a] -> ListZipper a
   fromListZ xs = ([], xs)

   toListZ :: ListZipper a -> [a]
   toListZ (bs, fs) = reverse bs ++ fs

   goForward :: ListZipper a -> Maybe (ListZipper a)
   goForward (_, [])    = Nothing
   goForward (bs, x:fs) = Just (x:bs, fs)

   goBack :: ListZipper a -> Maybe (ListZipper a)
   goBack ([], _)    = Nothing
   goBack (b:bs, fs) = Just (bs, b:fs)

   replaceHead :: a -> ListZipper a -> Maybe (ListZipper a)
   replaceHead _ (_, [])    = Nothing
   replaceHead y (bs, _:fs) = Just (bs, y:fs)

   insertAt :: a -> ListZipper a -> ListZipper a
   insertAt y (bs, fs) = (bs, y:fs)
   ```
2. **Binary Tree Zipper (`Day10.hs`):**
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

   attach :: Tree a -> Zipper a -> Zipper a
   attach t (_, bs) = (t, bs)

   modify :: (a -> a) -> Zipper a -> Zipper a
   modify _ (Empty, bs)      = (Empty, bs)
   modify f (Node x l r, bs) = (Node (f x) l r, bs)

   topMost :: Zipper a -> Zipper a
   topMost z@(_, []) = z
   topMost z         = maybe z topMost (goUp z)

   followPath :: [Dir] -> Zipper a -> Maybe (Zipper a)
   followPath []     z = Just z
   followPath (L:ds) z = goLeft z >>= followPath ds
   followPath (R:ds) z = goRight z >>= followPath ds

   findNode :: Eq a => a -> Tree a -> Maybe (Zipper a)
   findNode target tree = search (tree, [])
     where
       search (Empty, _) = Nothing
       search z@(Node x _ _, _)
         | x == target = Just z
         | otherwise   = case goLeft z >>= search of
                           Just found -> Just found
                           Nothing    -> goRight z >>= search
   ```
3. **Rose Tree Zipper (`Day10.hs`):**
   ```haskell
   goDownFirst :: RoseZipper a -> Maybe (RoseZipper a)
   goDownFirst (Rose _ [], _)      = Nothing
   goDownFirst (Rose x (c:cs), bs) = Just (c, RoseCrumb x [] cs : bs)

   goRightSibling :: RoseZipper a -> Maybe (RoseZipper a)
   goRightSibling (t, RoseCrumb p ls (r:rs) : bs) =
     Just (r, RoseCrumb p (t:ls) rs : bs)
   goRightSibling _ = Nothing

   goUpRose :: RoseZipper a -> Maybe (RoseZipper a)
   goUpRose (_, []) = Nothing
   goUpRose (t, RoseCrumb p ls rs : bs) =
     Just (Rose p (reverse ls ++ [t] ++ rs), bs)
   ```
4. **Custom `(:-)` Pipeline:**
   ```haskell
   (:-) :: a -> (a -> b) -> b
   x :- f = f x
   infixl 1 :-

   examplePipeline :: Tree Int -> Maybe (Tree Int)
   examplePipeline t =
     fmap (fst . topMost . modify (+ 100))
       ((t, []) :- (`maybe` goLeft) Nothing)  -- or: Just (t, []) >>= goLeft >>= goRight
   ```
   *(More idiomatically with `Maybe`: `Just (t, []) >>= goLeft >>= goRight`.)*
5. **Debug the Broken Code Fix:**
   - `LeftCrumb x r` must reconstruct `Node x t r` (not `Node x r t`, which swaps left and right children!).
   - Add `goUpFixed (_, []) = Nothing` to handle the root and satisfy `-Wall`.
   ```haskell
   goUpFixed :: Zipper a -> Maybe (Zipper a)
   goUpFixed (_, [])                  = Nothing
   goUpFixed (t, LeftCrumb x r : bs)  = Just (Node x t r, bs)
   goUpFixed (t, RightCrumb x l : bs) = Just (Node x l t, bs)
   ```

</details>
