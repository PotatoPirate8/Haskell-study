[← Previous: Day 07](day-07.md) | [Index](../README.md) | [Next: Day 09 →](day-09.md)

# Day 08 — Abstract Syntax Trees & Higher-Order Functions on Trees

- **Phase:** 2 — Typeclasses, Trees, Functors & Zippers
- **Syllabus:** Week 5 (Lectures 13–15, Lab 9–10)
- **Topics:** Abstract Syntax Trees, Higher-Order Functions on Trees
- **Target Time:** 1.5–2 hours

---

## 1. Reading Material

- **Course Notes:** Week 5 Lectures 13–15 (Abstract Syntax Trees, Higher Order Functions on Trees) & Lab 9–10.
- **Supplementary Reading (Optional):**
  - *Programming in Haskell* (Hutton): Ch. 8 (§8.6 Tautology Checker, §8.7 Abstract Machine).

---

## 2. How It Works

### Abstract Syntax Trees (ASTs)
An AST models programming language syntax directly as an algebraic data type—no parentheses or whitespace needed because tree structure encodes precedence:
```haskell
data Expr a
  = Val Int
  | Var a
  | Add (Expr a) (Expr a)
  | Mul (Expr a) (Expr a)
  deriving (Show, Eq)
```
Evaluating an AST with variable bindings (`Env a = [(a, Int)]`):
```haskell
eval :: Eq a => [(a, Int)] -> Expr a -> Maybe Int
eval _   (Val n)   = Just n
eval env (Var x)   = lookup x env
eval env (Add l r) = (+) <$> eval env l <*> eval env r
eval env (Mul l r) = (*) <$> eval env l <*> eval env r
```

### Higher-Order Functions on Trees (`mapTree`, `foldTree`)
Just as `map` and `foldr` abstract list recursion, `mapTree` and `foldTree` abstract tree recursion!
Every constructor in a recursive ADT gets one argument in its **catamorphism** (`fold`):
```haskell
data Tree a = Empty | Node a (Tree a) (Tree a)
  deriving (Show, Eq)

mapTree :: (a -> b) -> Tree a -> Tree b
mapTree _ Empty        = Empty
mapTree f (Node x l r) = Node (f x) (mapTree f l) (mapTree f r)

-- Replace Empty with v, and Node x l r with f x (fold l) (fold r)
foldTree :: (a -> b -> b -> b) -> b -> Tree a -> b
foldTree _ v Empty        = v
foldTree f v (Node x l r) = f x (foldTree f v l) (foldTree f v r)
```
Once you have `foldTree`, most tree functions become one-liners:
```haskell
sumTree   = foldTree (\x l r -> x + l + r) 0
depthTree = foldTree (\_ l r -> 1 + max l r) 0
inorder   = foldTree (\x l r -> l ++ [x] ++ r) []
```

### Folding an AST
For `data Expr a = Val Int | Var a | Add (Expr a) (Expr a) | Mul (Expr a) (Expr a)`, `foldExpr` takes **four** functions—one per constructor:
```haskell
foldExpr :: (Int -> b) -> (a -> b) -> (b -> b -> b) -> (b -> b -> b) -> Expr a -> b
foldExpr fVal fVar fAdd fMul expr = go expr
  where
    go (Val n)   = fVal n
    go (Var x)   = fVar x
    go (Add l r) = fAdd (go l) (go r)
    go (Mul l r) = fMul (go l) (go r)
```

### Common Pitfalls
- **Wrong `foldTree` function signature:** `Node` holds a value (`a`) plus two recursive subtrees (`b`, `b`), so the combining function must have type `a -> b -> b -> b`, not `a -> b -> b`.

### Key Tricks for Today's Practice
- **Reading `foldTree` arguments:** Inside `\x l r -> ...`, `l` and `r` are *already folded* subtree results of type `b`—for `mirrorTree`, simply swap them (`Node x r l`); for `allTree`, use `p x && l && r` with base `True`.
- **Bottom-up AST simplification:** In `simplify`, simplify both children *first* (`case (simplify l, simplify r) of ...`) so nested identities like `(1 + (-1)) * x` fold to `0 * x` and then `Val 0` in one pass!
- **Truth-table generator (`bools`):** `bools n` prefixes `False:` and `True:` onto `bools (n - 1)`, then `zip (nub vars) row` builds every boolean environment for `isTautology`.
- **`foldRose` pattern:** Reduce every child in `cs` via `map (foldRose f) cs` first, giving `[b]`, then pass `x` and that `[b]` list to `f`.

---

## 3. Practice Questions

> **Starter File:** [Day08.hs](../practise/Day08.hs) | **Run Tests:** `./tests/run_day.sh 08`

0. **Predict Before Running:**
   - What type does `foldTree (\x l r -> l ++ [x] ++ r) []` have?
   - If `simplify` only checks `(Val 0, r')` *before* simplifying children, what does `simplify (Mul (Add (Val 1) (Val (-1))) (Var "x"))` return?
   <details>
   <summary>Prediction Answers</summary>

   - `Tree a -> [a]` (inorder traversal).
   - It would fail to simplify to `Val 0` unless children are simplified **first** bottom-up (`case (simplify l, simplify r) of ...`)!

   </details>

1. **`foldTree` Conversions:** Using `foldTree` (no explicit recursion), implement:
   - `countNodes :: Tree a -> Int`
   - `mirrorTree :: Tree a -> Tree a` (swap left and right subtrees everywhere)
   - `allTree :: (a -> Bool) -> Tree a -> Bool`
   - `mapTreeViaFold :: (a -> b) -> Tree a -> Tree b`
2. **AST Manipulation:**
   - Using `foldExpr` above, write `varsIn :: Expr a -> [a]`, `prettyExpr :: Show a => Expr a -> String` (minimal or full parentheses), and `evalExpr :: (a -> Int) -> Expr a -> Int`.
   - Write `simplify :: Expr a -> Expr a` that folds constant expressions (`Add (Val 0) e -> e`, `Mul (Val 0) _ -> Val 0`, `Mul (Val 1) e -> e`, `Add (Val x) (Val y) -> Val (x + y)`).
3. **Boolean AST (Tautology Checker):**
   - Define `data Prop = Const Bool | PVar Char | Not Prop | And Prop Prop | Imply Prop Prop`.
   - Implement `isTautology :: Prop -> Bool` by extracting distinct variables, generating all boolean assignments, and testing `evalProp`.
4. **Rose Tree Fold:** Write `foldRose :: (a -> [b] -> b) -> Rose a -> b` and use it to compute `sumRose` and `flattenRose`.
5. **Debug the Broken Code:** Fix the `foldTree` arity error and the `Prop` tautology bug:
   ```haskell
   countBad = foldTree (\x acc -> 1 + acc) 0
   -- In isTautology:
   envsBad p = [zip (varsProp p) bs | bs <- bools (length (varsProp p))]
   ```
   <details>
   <summary>Debug Fix</summary>

   - `foldTree`'s step function takes **three** arguments (`\x l r -> ...`), not two!
   - `varsProp p` contains duplicates (e.g., `'A'` appears twice in `Imply (PVar 'A') (PVar 'A')`), causing contradictory/redundant assignments; apply `nub (varsProp p)` first.

   </details>

- **Edge Cases to Test:** Nested simplification `Mul (Add (Val 1) (Val (-1))) (Var "x") == Val 0`, tautology with repeated variable (`Imply (PVar 'A') (PVar 'A')`), and `Empty` tree in `allTree` (`True`!).

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> let t = Node 1 (Node 2 Empty Empty) (Node 3 Empty Empty)
> sumTree t
6
> mirrorTree t
Node 1 (Node 3 Empty Empty) (Node 2 Empty Empty)
> evalExpr (const 10) (Add (Var "x") (Mul (Val 2) (Val 3)))
16
```

</details>

<details>
<summary>Solutions</summary>

1. **`foldTree` Conversions:**
   ```haskell
   countNodes :: Tree a -> Int
   countNodes = foldTree (\_ l r -> 1 + l + r) 0

   mirrorTree :: Tree a -> Tree a
   mirrorTree = foldTree (\x l r -> Node x r l) Empty

   allTree :: (a -> Bool) -> Tree a -> Bool
   allTree p = foldTree (\x l r -> p x && l && r) True

   mapTreeViaFold :: (a -> b) -> Tree a -> Tree b
   mapTreeViaFold f = foldTree (\x l r -> Node (f x) l r) Empty
   ```
2. **AST Manipulation:**
   ```haskell
   varsIn :: Expr a -> [a]
   varsIn = foldExpr (const []) (:[]) (++) (++)

   prettyExpr :: Show a => Expr a -> String
   prettyExpr = foldExpr show show
     (\l r -> "(" ++ l ++ " + " ++ r ++ ")")
     (\l r -> "(" ++ l ++ " * " ++ r ++ ")")

   evalExpr :: (a -> Int) -> Expr a -> Int
   evalExpr env = foldExpr id env (+) (*)

   simplify :: Expr a -> Expr a
   simplify (Add l r) = case (simplify l, simplify r) of
     (Val 0, r')    -> r'
     (l', Val 0)    -> l'
     (Val x, Val y) -> Val (x + y)
     (l', r')       -> Add l' r'
   simplify (Mul l r) = case (simplify l, simplify r) of
     (Val 0, _)     -> Val 0
     (_, Val 0)     -> Val 0
     (Val 1, r')    -> r'
     (l', Val 1)    -> l'
     (Val x, Val y) -> Val (x * y)
     (l', r')       -> Mul l' r'
   simplify e = e
   ```
3. **Boolean AST (Tautology Checker):**
   ```haskell
   import Data.List (nub)

   data Prop = Const Bool | PVar Char | Not Prop | And Prop Prop | Imply Prop Prop
     deriving (Show, Eq)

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
   evalProp env (PVar c)    = maybe False id (lookup c env)
   evalProp env (Not p)     = not (evalProp env p)
   evalProp env (And p q)   = evalProp env p && evalProp env q
   evalProp env (Imply p q) = not (evalProp env p) || evalProp env q

   isTautology :: Prop -> Bool
   isTautology p = all (`evalProp` p) envs
     where
       vs   = nub (varsProp p)
       envs = [zip vs bs | bs <- bools (length vs)]
   ```
4. **Rose Tree Fold:**
   ```haskell
   data Rose a = Rose a [Rose a] deriving (Show, Eq)

   foldRose :: (a -> [b] -> b) -> Rose a -> b
   foldRose f (Rose x cs) = f x (map (foldRose f) cs)

   sumRose :: Rose Int -> Int
   sumRose = foldRose (\x cs -> x + sum cs)

   flattenRose :: Rose a -> [a]
   flattenRose = foldRose (\x cs -> x : concat cs)
   ```

**Alternative Solutions (Direct Structural Recursion, without `foldTree`/`foldExpr`/`foldRose`/`map`/`sum`/`concat`):**
```haskell
countNodesRec :: Tree a -> Int
countNodesRec Empty        = 0
countNodesRec (Node _ l r) = 1 + countNodesRec l + countNodesRec r

mirrorTreeRec :: Tree a -> Tree a
mirrorTreeRec Empty        = Empty
mirrorTreeRec (Node x l r) = Node x (mirrorTreeRec r) (mirrorTreeRec l)

allTreeRec :: (a -> Bool) -> Tree a -> Bool
allTreeRec _ Empty        = True
allTreeRec p (Node x l r) = p x && allTreeRec p l && allTreeRec p r

mapTreeRec :: (a -> b) -> Tree a -> Tree b
mapTreeRec _ Empty        = Empty
mapTreeRec f (Node x l r) = Node (f x) (mapTreeRec f l) (mapTreeRec f r)

varsInRec :: Expr a -> [a]
varsInRec (Val _)   = []
varsInRec (Var x)   = [x]
varsInRec (Add l r) = varsInRec l ++ varsInRec r
varsInRec (Mul l r) = varsInRec l ++ varsInRec r

prettyExprRec :: Show a => Expr a -> String
prettyExprRec (Val n)   = show n
prettyExprRec (Var x)   = show x
prettyExprRec (Add l r) = "(" ++ prettyExprRec l ++ " + " ++ prettyExprRec r ++ ")"
prettyExprRec (Mul l r) = "(" ++ prettyExprRec l ++ " * " ++ prettyExprRec r ++ ")"

evalExprRec :: (a -> Int) -> Expr a -> Int
evalExprRec _   (Val n)   = n
evalExprRec env (Var x)   = env x
evalExprRec env (Add l r) = evalExprRec env l + evalExprRec env r
evalExprRec env (Mul l r) = evalExprRec env l * evalExprRec env r

sumRoseRec :: Rose Int -> Int
sumRoseRec (Rose x cs) = x + sumSub cs
  where
    sumSub []     = 0
    sumSub (r:rs) = sumRoseRec r + sumSub rs

flattenRoseRec :: Rose a -> [a]
flattenRoseRec (Rose x cs) = x : flatSub cs
  where
    flatSub []     = []
    flatSub (r:rs) = flattenRoseRec r ++ flatSub rs
```

</details>
