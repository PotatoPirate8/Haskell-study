[← Previous: Day 09](day-09.md) | [Index](../README.md) | [Next: Day 11 →](day-11.md)

# Day 10 — Zippers (List & Tree Contexts)

- **Phase:** 2 — Typeclasses, Trees, Functors & Zippers
- **Syllabus:** Week 5 (Lectures 13–15, Lab 9–10)
- **Topics:** Zippers
- **Target Time:** 1.5–2 hours

---

## 1. Reading Material

- **Course Notes:** Week 5 Lectures 13–15 (Zippers) & Lab 9–10 (*Trees, Functors and Zippers*).
- **Supplementary Reading (Optional):**
  - *Learn You a Haskell*: Ch. 14 (*Zippers* — *Taking a walk*, *A very simple zipper*).
  - Haskell Wiki: *Zipper* (Huet's Zipper).

---

## 2. How It Works

### Why Zippers?
In an immutable language, updating a deep node in a tree normally requires rebuilding the path from the root. A **Zipper** turns a data structure inside-out around a **focus** (current element/subtree) plus **breadcrumbs** (the path back to the root), making local movement and edits **$O(1)$**!

### List Zipper
A list zipper splits a list at the cursor into `(focus/rest, reversed_prefix)`:
```haskell
type ListZipper a = ([a], [a])
-- (remaining elements from cursor forward, elements before cursor in reverse)

goForward :: ListZipper a -> Maybe (ListZipper a)
goForward (x:xs, bs) = Just (xs, x:bs)
goForward ([],   _)  = Nothing

goBack :: ListZipper a -> Maybe (ListZipper a)
goBack (xs, b:bs) = Just (b:xs, bs)
goBack (_,  [])   = Nothing
```

### Binary Tree Zipper
To move down left or right in `data Tree a = Empty | Node a (Tree a) (Tree a)`, we record which direction we took, the parent's value, and the **sibling subtree** we didn't enter:
```haskell
data Crumb a
  = LeftCrumb a (Tree a)   -- went left; saved parent value & right subtree
  | RightCrumb a (Tree a)  -- went right; saved parent value & left subtree
  deriving (Show, Eq)

type Breadcrumbs a = [Crumb a]
type Zipper a = (Tree a, Breadcrumbs a)

goLeft :: Zipper a -> Maybe (Zipper a)
goLeft (Node x l r, bs) = Just (l, LeftCrumb x r : bs)
goLeft (Empty, _)       = Nothing

goRight :: Zipper a -> Maybe (Zipper a)
goRight (Node x l r, bs) = Just (r, RightCrumb x l : bs)
goRight (Empty, _)       = Nothing

goUp :: Zipper a -> Maybe (Zipper a)
goUp (t, LeftCrumb x r  : bs) = Just (Node x t r, bs)
goUp (t, RightCrumb x l : bs) = Just (Node x l t, bs)
goUp (_, [])                  = Nothing

modify :: (a -> a) -> Zipper a -> Zipper a
modify f (Node x l r, bs) = (Node (f x) l r, bs)
modify _ z                = z

topMost :: Zipper a -> Zipper a
topMost z@(_, []) = z
topMost z         = maybe z topMost (goUp z)
```
Notice how chaining movements works cleanly with `>>=` (previewing Day 23!):
```haskell
Just (myTree, []) >>= goLeft >>= goRight >>= Just . modify (*10)
```

### Common Pitfalls
- **Mixing up `LeftCrumb` and `RightCrumb` fields:** When going **left**, you store the **right** subtree in `LeftCrumb`; when going **up** from `LeftCrumb x r`, the current focus `t` goes back on the **left** (`Node x t r`).
- **Forgetting `Maybe` on `goLeft`/`goRight`/`goUp`:** Trying to move past `Empty` or above the root must fail gracefully (or return `Maybe`) rather than crashing.

### Key Tricks for Today's Practice
- **`ListZipper` invariant:** Store `(xs, bs)` where `xs` is from the cursor forward and `bs` is the prefix *in reverse*. Moving forward/back is just moving the head from one list to the other (`O(1)`), and `toList` restores the full list with `reverse bs ++ xs`.
- **Tree zipper mnemonic:** `LeftCrumb x r` means *"I stepped left, saving parent `x` and right sibling `r`"*, so `goUp` puts the current focus `t` back on the left: `Node x t r`.
- **Path & search chaining:** Fold `[Dir]` over `Zipper` using `>>=` (`goLeft z >>= followPath ds`). In `findNode`, check the focus first, try the left subtree (`goLeft z >>= go`), and only fall back to the right subtree on `Nothing`.
- **Rose tree siblings = embedded list zipper:** Each `RoseCrumb` holds `(parentValue, leftSiblingsReversed, rightSiblings)`, so moving to the next sibling shifts `c` onto `ls` and pops `r` from `rs`, and `goUpRose` rebuilds `Rose p (reverse ls ++ [c] ++ rs)`.

---

## 3. Practice Questions

> **Starter File:** [Day10.hs](../practise/Day10.hs) | **Run Tests:** `./tests/run_day.sh 10`

0. **Predict Before Running:**
   - If you are at `(Empty, [LeftCrumb 1 (Node 3 Empty Empty)])`, what does `goUp` return?
   - What does `goForward ([], [3,2,1])` return?
   <details>
   <summary>Prediction Answers</summary>

   - `Just (Node 1 Empty (Node 3 Empty Empty), [])` (moving up from `Empty` is valid!).
   - `Nothing` (no elements remain ahead of the cursor).

   </details>

1. **List Zipper:**
   - Implement `ListZipper a` with `fromList`, `toList`, `goForward`, `goBack`, `replaceHead :: a -> ListZipper a -> Maybe (ListZipper a)`, and `insertAt :: a -> ListZipper a -> ListZipper a`.
2. **Tree Zipper Core:**
   - Implement `Zipper a` from memory without looking at the code above: `goLeft`, `goRight`, `goUp`, `attach :: Tree a -> Zipper a -> Zipper a`, `modify`, and `topMost`.
3. **Navigation by Path:**
   - Define `data Dir = L | R` and write `followPath :: [Dir] -> Zipper a -> Maybe (Zipper a)`.
   - Write `findNode :: Eq a => a -> Tree a -> Maybe (Zipper a)` that returns a zipper focused on the first node equal to `x` (BFS or DFS).
4. **Rose Tree Zipper (Challenge):**
   - For `data Rose a = Rose a [Rose a]`, design a `RoseCrumb a` storing `(parentValue, leftSiblingsReversed, rightSiblings)` and implement `goDownFirst`, `goRightSibling`, and `goUpRose`.
5. **Debug the Broken Code:** Spot the classic `goUp` reconstruction bug and `findNode` search bug:
   ```haskell
   goUpBad (t, LeftCrumb x r : bs) = Just (Node x r t, bs)

   findBad x (Node y _ _, _)
     | x == y = ...
   -- Bug: returns goLeft z >>= go directly without falling back to goRight on Nothing!
   ```
   <details>
   <summary>Debug Fix</summary>

   - `LeftCrumb x r` means we went **left**, so `t` must go back on the **left**: `Node x t r`.
   - In `findNode`, match `case goLeft z >>= go of { Just f -> Just f; Nothing -> goRight z >>= go }` so a miss in the left subtree still searches the right subtree!

   </details>

- **Edge Cases to Test:** `goUp` at the root returns `Nothing`; invalid path `[L, R, L]` in `followPath` returns `Nothing`; `findNode` finding a value in the *right* subtree when the left subtree doesn't contain it.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> let t = Node 1 (Node 2 (Node 4 Empty Empty) Empty) (Node 3 Empty Empty)
> fmap (fst . topMost . modify (*100)) (Just (t, []) >>= goLeft >>= goLeft)
Just (Node 1 (Node 2 (Node 400 Empty Empty) Empty) (Node 3 Empty Empty))
```

</details>

<details>
<summary>Solutions</summary>

1. **List Zipper:**
   ```haskell
   type ListZipper a = ([a], [a])

   fromListZ :: [a] -> ListZipper a
   fromListZ xs = (xs, [])

   toListZ :: ListZipper a -> [a]
   toListZ (xs, bs) = reverse bs ++ xs

   goForward :: ListZipper a -> Maybe (ListZipper a)
   goForward (x:xs, bs) = Just (xs, x:bs)
   goForward ([],   _)  = Nothing

   goBack :: ListZipper a -> Maybe (ListZipper a)
   goBack (xs, b:bs) = Just (b:xs, bs)
   goBack (_,  [])   = Nothing

   replaceHead :: a -> ListZipper a -> Maybe (ListZipper a)
   replaceHead y (_:xs, bs) = Just (y:xs, bs)
   replaceHead _ ([],   _)  = Nothing

   insertAt :: a -> ListZipper a -> ListZipper a
   insertAt y (xs, bs) = (y:xs, bs)
   ```
2. **Tree Zipper Core:**
   ```haskell
   attach :: Tree a -> Zipper a -> Zipper a
   attach t (_, bs) = (t, bs)
   -- (goLeft, goRight, goUp, modify, topMost as in Section 2)
   ```
3. **Navigation by Path & Search:**
   ```haskell
   data Dir = L | R deriving (Show, Eq)

   followPath :: [Dir] -> Zipper a -> Maybe (Zipper a)
   followPath []     z = Just z
   followPath (L:ds) z = goLeft z >>= followPath ds
   followPath (R:ds) z = goRight z >>= followPath ds

   findNode :: Eq a => a -> Tree a -> Maybe (Zipper a)
   findNode x tree = go (tree, [])
     where
       go (Empty, _) = Nothing
       go z@(Node y _ _, _)
         | x == y    = Just z
         | otherwise = case goLeft z >>= go of
                         Just found -> Just found
                         Nothing    -> goRight z >>= go
   ```
4. **Rose Tree Zipper:**
   ```haskell
   data Rose a = Rose a [Rose a] deriving (Show, Eq)
   data RoseCrumb a = RoseCrumb a [Rose a] [Rose a] deriving (Show, Eq)
   type RoseZipper a = (Rose a, [RoseCrumb a])

   goDownFirst :: RoseZipper a -> Maybe (RoseZipper a)
   goDownFirst (Rose x (c:cs), bs) = Just (c, RoseCrumb x [] cs : bs)
   goDownFirst (Rose _ [],     _)  = Nothing

   goRightSibling :: RoseZipper a -> Maybe (RoseZipper a)
   goRightSibling (c, RoseCrumb p ls (r:rs) : bs) = Just (r, RoseCrumb p (c:ls) rs : bs)
   goRightSibling (_, _)                          = Nothing

   goUpRose :: RoseZipper a -> Maybe (RoseZipper a)
   goUpRose (c, RoseCrumb p ls rs : bs) = Just (Rose p (reverse ls ++ [c] ++ rs), bs)
   goUpRose (_, [])                     = Nothing
   ```

**Alternative Solutions (`followPath` and `topMost` with explicit `case` instead of `>>=` / `maybe`):**
```haskell
followPathRec :: [Dir] -> Zipper a -> Maybe (Zipper a)
followPathRec []     z = Just z
followPathRec (L:ds) z = case goLeft z of
  Nothing -> Nothing
  Just z' -> followPathRec ds z'
followPathRec (R:ds) z = case goRight z of
  Nothing -> Nothing
  Just z' -> followPathRec ds z'

topMostRec :: Zipper a -> Zipper a
topMostRec z = case goUp z of
  Nothing -> z
  Just z' -> topMostRec z'
```

</details>
