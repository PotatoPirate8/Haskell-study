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

---

## 3. Practice Questions

1. **List Zipper:**
   - Implement `ListZipper a` with `fromList`, `toList`, `goForward`, `goBack`, `replaceHead :: a -> ListZipper a -> Maybe (ListZipper a)`, and `insertAt :: a -> ListZipper a -> ListZipper a`.
2. **Tree Zipper Core:**
   - Implement `Zipper a` from memory without looking at the code above: `goLeft`, `goRight`, `goUp`, `attach :: Tree a -> Zipper a -> Zipper a`, `modify`, and `topMost`.
3. **Navigation by Path:**
   - Define `data Dir = L | R` and write `followPath :: [Dir] -> Zipper a -> Maybe (Zipper a)`.
   - Write `findNode :: Eq a => a -> Tree a -> Maybe (Zipper a)` that returns a zipper focused on the first node equal to `x` (BFS or DFS).
4. **Rose Tree Zipper (Challenge):**
   - For `data Rose a = Rose a [Rose a]`, design a `RoseCrumb a` storing `(parentValue, leftSiblingsReversed, rightSiblings)` and implement `goDownFirst`, `goRightSibling`, and `goUpRose`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> let t = Node 1 (Node 2 (Node 4 Empty Empty) Empty) (Node 3 Empty Empty)
> fmap (fst . topMost . modify (*100)) (Just (t, []) >>= goLeft >>= goLeft)
Just (Node 1 (Node 2 (Node 400 Empty Empty) Empty) (Node 3 Empty Empty))
```

</details>
