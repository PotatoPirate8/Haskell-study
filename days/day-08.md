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

---

## 3. Practice Questions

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
