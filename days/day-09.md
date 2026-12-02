[← Previous: Day 08](day-08.md) | [Index](../README.md) | [Next: Day 10 →](day-10.md)

# Day 09 — Functors & Functor Laws

- **Phase:** 2 — Typeclasses, Trees, Functors & Zippers
- **Syllabus:** Week 5 (Lectures 13–15, Lab 9–10)
- **Topics:** Functors
- **Target Time:** 1.5–2 hours

---

## 1. Reading Material

- **Course Notes:** Week 5 Lectures 13–15 (Functors) & Lab 9–10.
- **Supplementary Reading (Optional):**
  - *Programming in Haskell* (Hutton): Ch. 12 (Monads and More, §12.1 Functors).
  - *Learn You a Haskell*: Ch. 7 (*The Functor typeclass*) & Ch. 11 (*Functors, Applicative Functors and Monoids*).

---

## 2. How It Works

### What Is a `Functor`?
A `Functor` is any **type constructor of kind `* -> *`** (a container or computational context taking one type parameter) whose contents can be mapped over while **preserving structure**:
```haskell
class Functor f where
  fmap :: (a -> b) -> f a -> f b

-- Infix operator alias in Data.Functor / Prelude:
-- (<$>) :: Functor f => (a -> b) -> f a -> f b
-- (<$>) = fmap
```

Check kinds in GHCi using `:k`!
- `Tree` has kind `* -> *` (valid `Functor` candidate).
- `Either e` has kind `* -> *` (valid `Functor`—maps over `Right`, leaves `Left` untouched).
- `Int` has kind `*` (cannot be a `Functor`).

```haskell
data Tree a = Empty | Node a (Tree a) (Tree a) deriving (Show, Eq)

instance Functor Tree where
  fmap _ Empty        = Empty
  fmap g (Node x l r) = Node (g x) (fmap g l) (fmap g r)

-- Function Functor: ((->) r)
-- fmap f g = f . g
```

### The Two Functor Laws (Exam Classic!)
Every lawful `Functor` instance must satisfy:
1. **Identity:** `fmap id == id`
2. **Composition:** `fmap (g . h) == fmap g . fmap h`

Why do the laws matter? They guarantee `fmap` **only transforms values** and never drops, duplicates, reorders, or alters the container shape!
For example, a broken instance that sets `fmap g (Node x l r) = Node (g x) Empty Empty` typechecks, **but violates both Functor laws**.

### Common Pitfalls
- **Writing `instance Functor (Tree a)`:** Wrong! `Functor` takes the type constructor `Tree`, **not** `Tree a`.
- **Two-parameter types:** For `data Pair a b = Pair a b` or `Either a b`, you must partially apply the first parameter: `instance Functor (Pair a) where fmap f (Pair x y) = Pair x (f y)`.
- **Contravariant positions:** If `a` appears as an *input* to a stored function (e.g., `newtype Predicate a = Pred (a -> Bool)`), you cannot write a `Functor` instance for it!

### Key Tricks for Today's Practice
- **Mechanical `fmap` recipe:** In any `data T a`, leave non-`a` constructors/fields unchanged (`Val n -> Val n`, `Err e -> Err e`), apply `f` directly to `a` fields (`Var x -> Var (f x)`), and apply `fmap f` recursively to sub-structures (`map (fmap f) cs` inside `Rose`).
- **Breaking Functor laws on purpose:** Any `fmap` that reverses, drops, or duplicates elements in a wrapper type immediately breaks `fmap id == id` (and usually composition too).
- **Peeling nested Functors:** Each `fmap` peels one layer (`* -> *`), so `(fmap . fmap) (+1)` reaches two layers deep (`Maybe [Int]` or `[Tree Int]`).
- **Function Functor intuition:** Substitute `f = (->) r` into `fmap :: (a -> b) -> f a -> f b` to get `(a -> b) -> (r -> a) -> (r -> b)`—the exact type of `(.)`!

---

## 3. Practice Questions

> **Starter File:** [Day09.hs](../practise/Day09.hs) | **Run Tests:** `./tests/run_day.sh 09`

0. **Predict Before Running:**
   - What is the kind (`:k` in GHCi) of `Tree`, `Result`, and `Result String`?
   - Which Functor law does `fmap _ _ = Empty` violate on `Node 1 Empty Empty`?
   <details>
   <summary>Prediction Answers</summary>

   - `Tree :: * -> *`, `Result :: * -> * -> *`, `Result String :: * -> *`.
   - Violates **Identity** (`fmap id (Node 1 Empty Empty) == Empty /= Node 1 Empty Empty`) and also **Composition** in general.

   </details>

1. **Write `Functor` Instances:** Implement `Functor` from scratch (without `deriving Functor`) for:
   - `data Box a = Box a`
   - `data LTree a = LLeaf a | LNode (LTree a) (LTree a)`
   - `data Expr a = Val Int | Var a | Add (Expr a) (Expr a)` (note: `fmap` renames variables!)
   - `data Result e a = Err e | Ok a`
   - `data Rose a = Rose a [Rose a]`
2. **Verify Laws (Equational Proof + GHCi):**
   - Prove both Functor laws by structural induction for `LTree`.
   - Write an unlawful `Functor` instance for `[a]` (e.g., reversing or duplicating elements) and demonstrate in GHCi which Functor law fails.
3. **Nested Functors:** Use `fmap . fmap` (or `(<$>)` twice) to apply `(+1)` inside `Maybe [Int]` and `[Tree Int]` without pattern matching.
4. **Function Functor:** Trace `(fmap (*2) (+3)) 10` and explain why `fmap` on `(->) r` is function composition `(.)`.
5. **Debug the Broken Code:** Fix both invalid `Functor` instance heads:
   ```haskell
   instance Functor (Box a) where
     fmap f (Box x) = Box (f x)

   instance Functor Result where
     fmap f (Ok x)  = Ok (f x)
     fmap _ (Err e) = Err e
   ```
   <details>
   <summary>Debug Fix</summary>

   - `Functor` requires kind `* -> *`: write `instance Functor Box` (not `Box a`) and `instance Functor (Result e)` (partially applied, not `Result`).

   </details>

- **Edge Cases to Test:** `fmap (+1) (Err "bad")` leaves `"bad"` untouched; `fmap (+1) (Val 3)` inside `Expr` leaves `Val 3` untouched; `(fmap . fmap) (+1) Nothing == Nothing`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> fmap (+1) (Add (Var "x") (Val 3))
-- wait: if Var holds Int, fmap (+1) (Add (Var 2) (Val 3)) == Add (Var 3) (Val 3)
> (fmap . fmap) (+1) (Just [1, 2, 3])
Just [2,3,4]
> fmap (*2) (+3) 10
26
```

</details>

<details>
<summary>Solutions</summary>

1. **`Functor` Instances:**
   ```haskell
   data Box a = Box a deriving (Show, Eq)
   instance Functor Box where
     fmap f (Box x) = Box (f x)

   data LTree a = LLeaf a | LNode (LTree a) (LTree a) deriving (Show, Eq)
   instance Functor LTree where
     fmap f (LLeaf x)   = LLeaf (f x)
     fmap f (LNode l r) = LNode (fmap f l) (fmap f r)

   data Expr a = Val Int | Var a | Add (Expr a) (Expr a) deriving (Show, Eq)
   instance Functor Expr where
     fmap _ (Val n)   = Val n
     fmap f (Var x)   = Var (f x)
     fmap f (Add l r) = Add (fmap f l) (fmap f r)

   data Result e a = Err e | Ok a deriving (Show, Eq)
   instance Functor (Result e) where
     fmap _ (Err e) = Err e
     fmap f (Ok x)  = Ok (f x)

   data Rose a = Rose a [Rose a] deriving (Show, Eq)
   instance Functor Rose where
     fmap f (Rose x cs) = Rose (f x) (map (fmap f) cs)
   ```
2. **Verify Laws (Equational Proof + Unlawful Example):**
   - **Law 1 (`fmap id t == t`) by structural induction on `t :: LTree a`:**
     - *Base (`t = LLeaf x`):* `fmap id (LLeaf x) = LLeaf (id x) = LLeaf x` ✓
     - *Inductive (`t = LNode l r`):* Assume `fmap id l == l` and `fmap id r == r`.
       `fmap id (LNode l r) = LNode (fmap id l) (fmap id r) = LNode l r` ✓
   - **Law 2 (`fmap (g . h) t == (fmap g . fmap h) t`) by induction on `t`:**
     - *Base (`t = LLeaf x`):* `fmap (g . h) (LLeaf x) = LLeaf ((g . h) x) = LLeaf (g (h x)) = fmap g (LLeaf (h x)) = fmap g (fmap h (LLeaf x))` ✓
     - *Inductive (`t = LNode l r`):* Assume IH for `l` and `r`:
       `fmap (g . h) (LNode l r) = LNode (fmap (g . h) l) (fmap (g . h) r) = LNode (fmap g (fmap h l)) (fmap g (fmap h r)) = fmap g (LNode (fmap h l) (fmap h r)) = (fmap g . fmap h) (LNode l r)` ✓
   - **Unlawful `[a]` wrapper:**
     ```haskell
     newtype BadList a = BadList [a] deriving (Show, Eq)
     instance Functor BadList where
       fmap f (BadList xs) = BadList (reverse (map f xs))
     -- GHCi failure: fmap id (BadList [1,2,3]) == BadList [3,2,1] /= BadList [1,2,3]
     ```
3. **Nested Functors:**
   ```haskell
   incMaybeList :: Maybe [Int] -> Maybe [Int]
   incMaybeList = (fmap . fmap) (+1)

   incListTree :: [Tree Int] -> [Tree Int]
   incListTree = (fmap . fmap) (+1)
   ```
4. **Function Functor Trace:**
   ```text
     (fmap (*2) (+3)) 10
   = ((*2) . (+3)) 10
   = (*2) ((+3) 10)
   = (*2) 13
   = 26
   ```
   For `((->) r)`, `fmap` has type `(a -> b) -> (r -> a) -> (r -> b)`, which lifts a post-processing function `(a -> b)` onto the output of `(r -> a)` via `(.)`.

**Alternative Solutions (Direct Recursion without `map` or `fmap . fmap`):**
```haskell
fmapRoseRec :: (a -> b) -> Rose a -> Rose b
fmapRoseRec f (Rose x cs) = Rose (f x) (mapChildren cs)
  where
    mapChildren []     = []
    mapChildren (r:rs) = fmapRoseRec f r : mapChildren rs

incMaybeListRec :: Maybe [Int] -> Maybe [Int]
incMaybeListRec Nothing   = Nothing
incMaybeListRec (Just xs) = Just (incList xs)
  where
    incList []     = []
    incList (y:ys) = (y + 1) : incList ys

incListTreeRec :: [Tree Int] -> [Tree Int]
incListTreeRec []     = []
incListTreeRec (t:ts) = mapTree (+1) t : incListTreeRec ts
  where
    mapTree _ Empty        = Empty
    mapTree g (Node x l r) = Node (g x) (mapTree g l) (mapTree g r)
```

</details>
