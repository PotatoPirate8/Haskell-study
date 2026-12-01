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

---

## 3. Practice Questions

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

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> runState (relabel (Node (Leaf 'a') (Node (Leaf 'b') (Leaf 'c')))) 0
(Node (Leaf 0) (Node (Leaf 1) (Leaf 2)),3)
> example [1,3] [2,4]
[(1,2),(1,4),(3,4)]
```

</details>
