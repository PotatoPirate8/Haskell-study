[← Day 09](day-09.md) | [Index](../README.md) | [Day 11 →](day-11.md)

# Day 10 — Tree Folds, Tree Maps & `Functor` (Kinds & Laws)

- **Phase:** 2 — Higher-Order Functions, ADTs, Typeclasses, Trees & Zippers
- **Syllabus:** Week 8 (Lecture 22 + Tree HOF synthesis from Week 7)
- **Slides & PDFs:** [Haskell_Lecture_22.pdf](../slides/Week%208%20Lectures/Haskell_Lecture_22.pdf)
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) (§§4.3, 5.3)
- **Target Time:** 2 hours

---

## 1. Reading Material

- **Course Slides:**
  - [Haskell_Lecture_22.pdf](../slides/Week%208%20Lectures/Haskell_Lecture_22.pdf) — Tree mapping functions (`lTMap`, `iTMap`, `mTMap`), `Functor` class (`fmap`), kinds (`*` vs `* -> *`, `Either a`), `Maybe`/`Either`/`safeDiv`/`findElement`/`safeDivideEither`, Functor laws.
- **Supplementary Reading (Optional):**
  - *Programming in Haskell* (Hutton, 2nd ed.): Ch. 8 (§8.6 Tautology checker) & Ch. 12 (§12.1 Functors).
  - *Learn You a Haskell for Great Good!* (LYAH): Ch. 7 (*The Functor typeclass*) & Ch. 11 (*Functors, Applicative Functors and Monoids*).

---

## 2. How It Works

### Tree Maps & Tree Folds
Just as `map` and `foldr` abstract recursion over lists, **tree maps** and **tree folds** replace constructors of a custom tree/AST type:
- **Mapping over 3 tree shapes (`Lecture 22`):**
  ```haskell
  lTMap :: (a -> b) -> LTree a -> LTree b
  lTMap g (LLeaf x)   = LLeaf (g x)
  lTMap g (LNode l r) = LNode (lTMap g l) (lTMap g r)

  iTMap :: (a -> b) -> Tree a -> Tree b
  iTMap _ Empty        = Empty
  iTMap g (Node x l r) = Node (g x) (iTMap g l) (iTMap g r)

  mTMap :: (a -> b) -> Rose a -> Rose b
  mTMap g (Rose x ts) = Rose (g x) (map (mTMap g) ts)
  ```
  Notice how `mTMap` uses list `map` to apply `mTMap g` recursively across the list of child subtrees `ts`!
- **Folding trees & ASTs (`Day08.hs`):**
  - `foldTree f v` replaces `Node` with `f` and `Empty` with `v`:
    `countNodes = foldTree (\_ l r -> 1 + l + r) 0`
    `mirrorTree = foldTree (\x l r -> Node x r l) Empty`
  - `foldExpr fVal fVar fAdd fMul` replaces each AST constructor, enabling `varsIn`, `prettyExpr`, `evalExpr`, and bottom-up constant folding (`simplify`).

### `Functor`, Kinds (`*` vs `* -> *`) & Standard Instances
```haskell
class Functor f where
  fmap :: (a -> b) -> f a -> f b
```
- **Kinds (`:k` in GHCi):**
  - Concrete types like `Int`, `Bool`, `Maybe Int` have kind `*`.
  - A `Functor` instance requires a **type constructor of kind `* -> *`** (takes 1 type argument to produce a concrete type).
  - `[]`, `Maybe`, `Box`, `LTree`, and `MTree`/`Rose` all have kind `* -> *`.
  - `Either` has kind `* -> * -> *` (takes 2 type args), so `Either` itself **cannot** be a `Functor`; **partially applied `Either e`** has kind `* -> *`, leaving `Left e` untouched and mapping only over `Right x`:
    ```haskell
    instance Functor (Either e) where
      fmap _ (Left err) = Left err
      fmap f (Right x)  = Right (f x)
    ```
- **Error-handling utilities (`Lecture 22`):**
  - `safeDiv :: Int -> Int -> Maybe Int` returns `Nothing` on `0`.
  - `findElement :: Eq a => a -> [a] -> Maybe a` returns `Nothing` or `Just y`.
  - `safeDivideEither :: Double -> Double -> Either String Double` checks `0` (`Left "Division by zero"`), `isInfinite` (`Left "Numerical overflow"`), and `isNaN` (`Left "Not a number result"`).

### The Two Functor Laws (Exam Essential!)
GHC does **not** verify these automatically—every valid `Functor` instance must preserve structure and obey:
1. **Identity:** `fmap id x == x`
2. **Composition:** `fmap (f . g) x == (fmap f . fmap g) x`

**Law-breaking counterexample:**
```haskell
data Counter a = Counter Int a deriving (Show, Eq)
instance Functor Counter where
  fmap f (Counter n x) = Counter (n + 1) (f x)  -- VIOLATES both laws!
-- fmap id (Counter 0 'a') == Counter 1 'a' /= Counter 0 'a'
```

### Key Tricks for Today's Practice
- **Bottom-up `simplify` via `foldExpr` (`Day08.hs`):** Because `foldExpr` folds subtrees first, `Add (Val 1) (Val (-1))` simplifies to `Val 0` *before* `simpMul` sees it, automatically simplifying `Mul (Add (Val 1) (Val (-1))) (Var "x")` to `Val 0`!
- **`isTautology` (`Day08.hs`):** Collect unique variables with `nub`, generate all $2^n$ Boolean assignments via `bools n`, and check `all (\env -> evalProp env p) envs`.
- **Composing `fmap` (`Day09.hs`):** To map inside nested containers like `Maybe [Int]` or `[Tree Int]`, stack `fmap` / `map`:
  - `incMaybeList = fmap (map (+ 1))` (or `fmap (fmap (+ 1))`)
  - `incListTree = map (fmap (+ 1))`

---

## 3. Practice Questions

> **Starter Files:** [Day08.hs](../practise/Day08.hs) & [Day09.hs](../practise/Day09.hs) | **Run Tests:** `./tests/run_day.sh 08` and `./tests/run_day.sh 09`

0. **Predict Before Running:** Predict the result, kind (`:k`), or error of:
   - `:k Either` vs `:k Either String` vs `:k Maybe Int`
   - `fmap (+1) (Left "oops" :: Either String Int)`
   - `fmap (map (*2)) (Just [1, 2, 3])`
   - `simplify (Mul (Add (Val 1) (Val (-1))) (Var "x"))`
   - Does `instance Functor Tree where fmap _ Empty = Empty; fmap f (Node x l r) = Node (f x) Empty Empty` satisfy the Functor Identity law?
   <details>
   <summary>Prediction Answers</summary>

   - `Either :: * -> * -> *`, `Either String :: * -> *`, `Maybe Int :: *`.
   - `Left "oops"` (`Left` is untouched).
   - `Just [2, 4, 6]`.
   - `Val 0` (bottom-up folding reduces `1 + (-1)` to `0`, then `0 * x` to `0`).
   - **No!** It drops `l` and `r`, violating `fmap id t == t` on any tree with children.

   </details>

1. **Tree, AST & Rose Folds ([Day08.hs](../practise/Day08.hs)):** Implement:
   - Using `foldTree`: `countNodes`, `mirrorTree`, `allTree`, `mapTreeViaFold`.
   - Using `foldExpr`: `varsIn`, `prettyExpr`, `evalExpr`, `simplify`.
   - `isTautology :: Prop -> Bool` (truth-table evaluator for `Prop`).
   - `foldRose :: (a -> [b] -> b) -> Rose a -> b`, `sumRose`, and `flattenRose`.
2. **`Functor` Instances & Nested Mapping ([Day09.hs](../practise/Day09.hs)):**
   - Write `Functor` instances for `Box`, `LTree`, `Expr`, `Result e`, and `Rose`.
   - Implement `incMaybeList :: Maybe [Int] -> Maybe [Int]` and `incListTree :: [Tree Int] -> [Tree Int]`.
3. **Verify Functor Laws & `safeDivideEither` (GHCi):**
   - Test both Functor laws (`fmap id x == x` and `fmap ((+1) . (*2)) x == (fmap (+1) . fmap (*2)) x`) on `LTree`, `Result String Int`, and `Rose`.
   - Implement `safeDivideEither :: Double -> Double -> Either String Double` handling `0`, `isInfinite`, and `isNaN`.
4. **Debug the Broken Code:** Identify why each snippet fails to compile or violates a Functor law:
   ```haskell
   data Pair a b = Pair a b deriving (Show, Eq)
   instance Functor Pair where
     fmap f (Pair x y) = Pair x (f y)

   data Box' a = Box' a deriving (Show, Eq)
   instance Functor Box' where
     fmap f (Box' x) = Box' (f x)
   -- Check: why does `instance Functor (Either e)` skip `Left`, and why does the Pair instance above fail?
   ```
- **Edge Cases to Test:** `countNodes Empty == 0`, `allTree even Empty == True`, `simplify (Add (Val 0) (Mul (Val 1) (Var "x")))`, `isTautology (Imply (PVar 'A') (PVar 'B'))`, `fmap (+1) (Err "bad" :: Result String Int)`, `incMaybeList Nothing`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> let e = Add (Var "x") (Mul (Val 2) (Val 3))
> evalExpr (const 10) e
16
> simplify (Add (Val 0) (Mul (Val 1) (Var "x")))
Var "x"
> isTautology (Imply (PVar 'A') (PVar 'A'))
True
> sumRose (Rose 1 [Rose 2 [], Rose 3 []])
6
> fmap (*2) (Rose (1 :: Int) [Rose 2 []])
Rose 2 [Rose 4 []]
> incMaybeList (Just [1, 2, 3])
Just [2,3,4]
> incMaybeList Nothing
Nothing
```

Run automated tests:
```bash
./tests/run_day.sh 08
# Day08: ALL 13 PASSED
./tests/run_day.sh 09
# Day09: ALL 9 PASSED
```

</details>

<details>
<summary>Solutions</summary>

```haskell
-- Day08.hs (implementations to fill in)
import Data.List (nub)

countNodes :: Tree a -> Int
countNodes = foldTree (\_ l r -> 1 + l + r) 0

mirrorTree :: Tree a -> Tree a
mirrorTree = foldTree (\x l r -> Node x r l) Empty

allTree :: (a -> Bool) -> Tree a -> Bool
allTree p = foldTree (\x l r -> p x && l && r) True

mapTreeViaFold :: (a -> b) -> Tree a -> Tree b
mapTreeViaFold g = foldTree (\x l r -> Node (g x) l r) Empty

varsIn :: Expr a -> [a]
varsIn = foldExpr (const []) (:[]) (++) (++)

prettyExpr :: Show a => Expr a -> String
prettyExpr = foldExpr show show (\l r -> "(" ++ l ++ " + " ++ r ++ ")")
                                (\l r -> "(" ++ l ++ " * " ++ r ++ ")")

evalExpr :: (a -> Int) -> Expr a -> Int
evalExpr env = foldExpr id env (+) (*)

simplify :: Expr a -> Expr a
simplify = foldExpr Val Var simpAdd simpMul
  where
    simpAdd (Val 0) r       = r
    simpAdd l       (Val 0) = l
    simpAdd (Val a) (Val b) = Val (a + b)
    simpAdd l       r       = Add l r

    simpMul (Val 0) _       = Val 0
    simpMul _       (Val 0) = Val 0
    simpMul (Val 1) r       = r
    simpMul l       (Val 1) = l
    simpMul (Val a) (Val b) = Val (a * b)
    simpMul l       r       = Mul l r

varsProp :: Prop -> [Char]
varsProp (Const _)   = []
varsProp (PVar c)    = [c]
varsProp (Not p)     = varsProp p
varsProp (And p q)   = varsProp p ++ varsProp q
varsProp (Imply p q) = varsProp p ++ varsProp q

bools :: Int -> [[Bool]]
bools 0 = [[]]
bools n = map (False :) bss ++ map (True :) bss
  where bss = bools (n - 1)

evalProp :: [(Char, Bool)] -> Prop -> Bool
evalProp _   (Const b)   = b
evalProp env (PVar c)    = case lookup c env of
  Just b  -> b
  Nothing -> error ("evalProp: unbound var " ++ [c])
evalProp env (Not p)     = not (evalProp env p)
evalProp env (And p q)   = evalProp env p && evalProp env q
evalProp env (Imply p q) = not (evalProp env p) || evalProp env q

isTautology :: Prop -> Bool
isTautology p = all (\env -> evalProp env p) envs
  where
    vs   = nub (varsProp p)
    envs = [zip vs bs | bs <- bools (length vs)]

foldRose :: (a -> [b] -> b) -> Rose a -> b
foldRose f (Rose x cs) = f x (map (foldRose f) cs)

sumRose :: Rose Int -> Int
sumRose = foldRose (\x rs -> x + sum rs)

flattenRose :: Rose a -> [a]
flattenRose = foldRose (\x rss -> x : concat rss)
```

```haskell
-- Day09.hs (Functor instances & helpers)
instance Functor Box where
  fmap f (Box x) = Box (f x)

instance Functor LTree where
  fmap f (LLeaf x)   = LLeaf (f x)
  fmap f (LNode l r) = LNode (fmap f l) (fmap f r)

instance Functor Expr where
  fmap _ (Val n)   = Val n
  fmap f (Var x)   = Var (f x)
  fmap f (Add l r) = Add (fmap f l) (fmap f r)

instance Functor (Result e) where
  fmap _ (Err e) = Err e
  fmap f (Ok x)  = Ok (f x)

instance Functor Rose where
  fmap f (Rose x cs) = Rose (f x) (map (fmap f) cs)

incMaybeList :: Maybe [Int] -> Maybe [Int]
incMaybeList = fmap (map (+ 1))

incListTree :: [Tree Int] -> [Tree Int]
incListTree = map (fmap (+ 1))
```

**Debug Fix:** `Pair` has kind `* -> * -> *`, so `instance Functor (Pair a)` (partially applied!) has the required kind `* -> *`.

</details>
