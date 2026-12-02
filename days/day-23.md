[← Previous: Day 22](day-22.md) | [Index](../README.md) | [Next: Day 24 →](day-24.md)

# Day 23 — Monads (Class, Laws & Examples)

- **Phase:** 4 — Interpreters, I/O, Parsing, Applicatives & Monads
- **Syllabus:** Week 10 (Lectures 28–30, Lab 19–20)
- **Topics:** Monads, Monads Examples *(Note: Java FP in Week 10 is excluded for the Haskell-only exam)*
- **Target Time:** 2 hours

---

## 1. Reading Material

- **Course Notes:** Week 10 Lectures 28–30 (Monads, Monads Examples) & Lab 19–20 (*Monads in Haskell*). *(Skip "Functional Programming in Java".)*
- **Supplementary Reading (Optional):**
  - *Programming in Haskell* (Hutton): Ch. 12 (§12.3 Monads).
  - *Learn You a Haskell*: Ch. 12 (*A Fistful of Monads*) & Ch. 13 (*For a Few Monads More*).

---

## 2. How It Works

### What `Monad` Adds Beyond `Applicative`
In `Applicative`, the sequence of effects is static/fixed upfront.
In `Monad`, the **next computation can depend dynamically on the result of the previous one** via bind `(>>=)`:

```haskell
class Applicative m => Monad m where
  (>>=)  :: m a -> (a -> m b) -> m b
  return :: a -> m b
  return = pure
```

### `do`-Notation Desugaring (Frequently Tested!)
`do`-notation is pure syntactic sugar for `(>>=)` and `(>>)`:
```haskell
-- do-notation:
prog = do
  x <- mx
  y <- my x
  putSomething     -- result discarded
  return (x + y)

-- Desugared into (>>=) and (>>):
prog' =
  mx >>= \x ->
  my x >>= \y ->
  putSomething >>
  return (x + y)
```
Note: If a `let` appears inside `do`, it desugars to `let ... in (...)`:
```haskell
do x <- mx
   let z = x + 1
   return z
-- becomes:
mx >>= \x -> let z = x + 1 in return z
```

### Classic Monad Examples
1. **`Maybe` (Fail-fast computation):**
   `Nothing >>= _ = Nothing`, `(Just x) >>= f = f x`.
2. **`Either e` (Fail-fast with error message):**
   `Left err >>= _ = Left err`, `Right x >>= f = f x`.
3. **List `[]` (Non-determinism / backtracking):**
   `xs >>= f = concatMap f xs`.
   Example: `[(x, y) | x <- [1,2], y <- [3,4]]` is identical to `[1,2] >>= \x -> [3,4] >>= \y -> return (x, y)`!
4. **`State s` (Threading mutable state purely):**
   ```haskell
   newtype State s a = S (s -> (a, s))

   runState :: State s a -> s -> (a, s)
   runState (S f) s = f s

   instance Functor (State s) where
     fmap g (S f) = S (\s -> let (a, s') = f s in (g a, s'))

   instance Applicative (State s) where
     pure x = S (\s -> (x, s))
     (S fg) <*> (S fx) = S (\s -> let (g, s1) = fg s
                                      (x, s2) = fx s1
                                  in (g x, s2))

   instance Monad (State s) where
     (S fx) >>= k = S (\s -> let (a, s1) = fx s in runState (k a) s1)

   get :: State s s
   get = S (\s -> (s, s))

   put :: s -> State s ()
   put s' = S (\_ -> ((), s'))
   ```

### The Three Monad Laws
1. **Left identity:** `return a >>= f == f a`
2. **Right identity:** `m >>= return == m`
3. **Associativity:** `(m >>= f) >>= g == m >>= (\x -> f x >>= g)`

### Common Pitfalls
- **Writing `Monad` without `Functor` and `Applicative`:** Modern GHC enforces the **Functor–Applicative–Monad (FAM)** hierarchy (`Functor m => Applicative m => Monad m`). Always write all three instances!
- **Forgetting `return` wraps a value:** Inside `do`, the last line must have type `m b`, not `b`.

### Key Tricks for Today's Practice
- **Desugaring `do` line-by-line:** Each `x <- e` becomes `e >>= \x -> ...`, and the final line stays an expression of type `m b`.
- **Counter in `State Int` (`fresh` + `relabel`):** `fresh` reads `n <- get`, writes `put (n + 1)`, and returns `n`. Then `relabel` uses `Applicative` style: `Leaf <$> fresh` and `Node <$> relabel l <*> relabel r` (threads state left-to-right automatically!).
- **Guarded backtracking in `[]`:** `guard cond` (from `Control.Monad`) produces `[()]` if `True` and `[]` if `False`, pruning invalid branches in list `do`-blocks.
- **Expression Monad = Substitution:** Think of `Expr a` as an expression with holes of type `a` (`Var a`). Then `(>>=) :: Expr a -> (a -> Expr b) -> Expr b` replaces every `Var x` with `f x`, leaves `Val n` alone, and recurses into `Add`.

---

## 3. Practice Questions

> **Starter File:** [Day23.hs](../practise/Day23.hs) | **Run Tests:** `./tests/run_day.sh 23`

0. **Predict Before Running:**
   - What does `Just 5 >>= \x -> Nothing >>= \y -> return (x + y)` evaluate to?
   - In `State`, why does `S fg <*> S fx` pass `s1` (not `s`) to `fx`?
   <details>
   <summary>Prediction Answers</summary>

   - `Nothing` (fail-fast short-circuiting).
   - Because `fg` may update the state from `s` to `s1`, and effects must sequence left-to-right!

   </details>

1. **Desugaring Practice:** Manually rewrite without `do`:
   ```haskell
   example xs ys = do
     x <- xs
     y <- ys
     if x < y then return (x, y) else []
   ```
2. **Relabeling a Tree with `State`:** Given `data Tree a = Leaf a | Node (Tree a) (Tree a)`:
   - Write `relabel :: Tree a -> State Int (Tree Int)` that replaces every leaf value with a unique increasing integer (`0, 1, 2, ...`).
   - Implement `fresh :: State Int Int` using `get` and `put`.
3. **List Monad Backtracking:** Using `do`-notation on `[]` (with `Control.Monad.guard`), find all `(a, b, c)` triples in `[1..20]` forming right triangles, or solve a 4-element permutation / subset-sum problem.
4. **Monad for Trees / Expressions:** Implement `Monad` for `data Expr a = Var a | Val Int | Add (Expr a) (Expr a)` where `(>>=)` performs **variable substitution** (`Expr a -> (a -> Expr b) -> Expr b`)!
5. **Debug the Broken Code:** Spot the state-threading bug and missing FAM instances:
   ```haskell
   freshBad :: State Int Int
   freshBad = do
     put . (+1) =<< get
     get   -- BUG: returns n+1 instead of old n, or forgets to thread s1!

   -- In State (<*>):
   S fg <*> S fx = S (\s -> let (g, _) = fg s; (x, s2) = fx s in (g x, s2))
   ```
   <details>
   <summary>Debug Fix</summary>

   - In `State (<*>)`, `fx` must receive `s1` from `fg s` (not the original `s`), otherwise `fg`'s state update is silently lost!
   - In `fresh`, bind `n <- get`, call `put (n + 1)`, and `return n` so labeling starts at `0` (not `1`).

   </details>

- **Edge Cases to Test:** Empty list in `example [] [1,2]`, single `Leaf` in `relabel`, and `Val n >>= f == Val n` (unchanged constant nodes in `Expr`).

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> runState (relabel (Node (Leaf 'a') (Node (Leaf 'b') (Leaf 'c')))) 0
(Node (Leaf 0) (Node (Leaf 1) (Leaf 2)),3)
> example [1,3] [2,4]
[(1,2),(1,4),(3,4)]
```

</details>

<details>
<summary>Solutions</summary>

1. **Desugaring Practice:**
   ```haskell
   example :: Ord a => [a] -> [a] -> [(a, a)]
   example xs ys =
     xs >>= \x ->
     ys >>= \y ->
     if x < y then return (x, y) else []
   ```
2. **Relabeling a Tree with `State`:**
   ```haskell
   data Tree a = Leaf a | Node (Tree a) (Tree a) deriving (Show, Eq)

   fresh :: State Int Int
   fresh = do
     n <- get
     put (n + 1)
     return n

   relabel :: Tree a -> State Int (Tree Int)
   relabel (Leaf _)   = Leaf <$> fresh
   relabel (Node l r) = Node <$> relabel l <*> relabel r
   ```
3. **List Monad Backtracking:**
   ```haskell
   import Control.Monad (guard)

   rightTriangles :: [(Int, Int, Int)]
   rightTriangles = do
     c <- [1..20]
     b <- [1..c]
     a <- [1..b]
     guard (a*a + b*b == c*c)
     return (a, b, c)
   ```
4. **Monad for Expressions (Variable Substitution):**
   ```haskell
   data Expr a = Var a | Val Int | Add (Expr a) (Expr a) deriving (Show, Eq)

   instance Functor Expr where
     fmap f (Var x)   = Var (f x)
     fmap _ (Val n)   = Val n
     fmap f (Add l r) = Add (fmap f l) (fmap f r)

   instance Applicative Expr where
     pure = Var
     Var f   <*> mx = fmap f mx
     Val n   <*> _  = Val n
     Add l r <*> mx = Add (l <*> mx) (r <*> mx)

   instance Monad Expr where
     Var x   >>= f = f x
     Val n   >>= _ = Val n
     Add l r >>= f = Add (l >>= f) (r >>= f)
   ```

**Alternative Solutions (Explicit State-Passing & Recursive Loops, without `State`/`<$>`/`<*>`/`do`/`guard`):**
```haskell
relabelRec :: Int -> Tree a -> (Tree Int, Int)
relabelRec n (Leaf _)   = (Leaf n, n + 1)
relabelRec n (Node l r) =
  let (l', n1) = relabelRec n l
      (r', n2) = relabelRec n1 r
  in (Node l' r', n2)

rightTrianglesRec :: [(Int, Int, Int)]
rightTrianglesRec = goC 1
  where
    goC c | c > 20    = []
          | otherwise = goB c 1 ++ goC (c + 1)
    goB c b | b > c     = []
            | otherwise = goA c b 1 ++ goB c (b + 1)
    goA c b a
      | a > b            = []
      | a*a + b*b == c*c = (a, b, c) : goA c b (a + 1)
      | otherwise        = goA c b (a + 1)
```

</details>
