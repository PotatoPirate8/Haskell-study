[← Previous: Day 20](day-20.md) | [Index](../README.md) | [Next: Day 22 →](day-22.md)

# Day 21 — Applicatives (Class & Examples)

- **Phase:** 4 — Interpreters, I/O, Parsing, Applicatives & Monads
- **Syllabus:** Week 9–10 (Lectures 25–30, Lab 17–20)
- **Topics:** Applicatives, Applicatives Examples, Applicatives Class
- **Target Time:** 1.5–2 hours

---

## 1. Reading Material

- **Course Notes:** Week 9 Lectures 25–27 (Applicatives) & Week 10 Lectures 28–30 (Applicatives Examples, Applicatives Class), Lab 17–20.
- **Supplementary Reading (Optional):**
  - *Programming in Haskell* (Hutton): Ch. 12 (§12.2 Applicatives).
  - *Learn You a Haskell*: Ch. 11 (*Applicative functors*).

---

## 2. How It Works

### Why `Applicative`?
`Functor` maps a **1-argument** function over a context: `fmap :: (a -> b) -> f a -> f b`.
What if we have a **multi-argument** function `g :: a -> b -> c` and contextual values `fa :: f a` and `fb :: f b`?
If you try `fmap g fa`, you get `f (b -> c)`—a function trapped *inside* the context `f`! `Applicative` gives us `(<*>)` to apply a contextual function to a contextual argument, and `pure` to lift a plain value into `f`:

```haskell
class Functor f => Applicative f where
  pure  :: a -> f a
  (<*>) :: f (a -> b) -> f a -> f b
```
With `(<$>) = fmap`, chaining multi-argument functions reads almost like normal application:
```haskell
-- Applying g :: a -> b -> c -> d to contextual args:
g <$> fa <*> fb <*> fc
```

### Standard `Applicative` Examples
1. **`Maybe` (short-circuiting failure):**
   ```haskell
   pure = Just
   Nothing <*> _ = Nothing
   (Just f) <*> mx = fmap f mx
   ```
   `(+) <$> Just 3 <*> Just 5 == Just 8`, while `(+) <$> Just 3 <*> Nothing == Nothing`.

2. **Lists `[]` (Cartesian product / non-determinism vs `ZipList`):**
   ```haskell
   -- Standard [] instance: all combinations
   pure x = [x]
   fs <*> xs = [f x | f <- fs, x <- xs]
   -- [(+1), (*10)] <*> [1, 2] == [2, 3, 10, 20]

   -- ZipList instance: pairwise application
   -- pure x = ZipList (repeat x)
   -- ZipList fs <*> ZipList xs = ZipList (zipWith ($) fs xs)
   ```

3. **`IO` (sequence effects left-to-right):**
   ```haskell
   getTwoLines :: IO (String, String)
   getTwoLines = (,) <$> getLine <*> getLine
   ```

### Useful Combinators & Laws
- `(*>)` and `(<*)`: run both effects, keep only the right (`*>`) or left (`<*`) value. Extremely useful in **parsers** (`char '(' *> expr <* char ')'`)!
- `sequenceA :: Applicative f => [f a] -> f [a]`
- **Applicative Laws:**
  1. Identity: `pure id <*> v == v`
  2. Homomorphism: `pure f <*> pure x == pure (f x)`
  3. Interchange: `u <*> pure y == pure ($ y) <*> u`
  4. Composition: `pure (.) <*> u <*> v <*> w == u <*> (v <*> w)`

### Common Pitfalls
- **Writing `Applicative` without `Functor`:** GHC requires a `Functor f` instance before `instance Applicative f`.
- **Wrong `pure` for `ZipList`:** In `ZipList`, `pure x` *must* be `repeat x` (infinite!), not `[x]`, otherwise `pure id <*> ZipList [1,2,3]` truncates to `[1]` and breaks the Identity law!

### Key Tricks for Today's Practice
- **Making `pure` lawful on zip-like structures (`ZipList`, `Tree`):** In `ZipList`, `pure x = ZipList (repeat x)`; similarly, for a zip-style `Applicative Tree`, `pure x` must be an **infinite tree** (`Node x (pure x) (pure x)`) so `pure id <*> t == t` works for trees of any shape!
- **Why `Val err` accumulates errors while `Monad` cannot:** `(<*>)` evaluates *both* `f` and `x` independently before combining (`Invalid e1 <*> Invalid e2 = Invalid (e1 ++ e2)`). In contrast, `(>>=) :: m a -> (a -> m b) -> m b` *needs* an `a` from the left side before it can even call the right-hand continuation!
- **`mySequenceA` via `foldr`:** Fold from the right starting at `pure []`, using `(:) <$> fx <*> acc` (or `liftA2 (:)`) to prepend each element inside the `Applicative` context.

---

## 3. Practice Questions

> **Starter File:** [Day21.hs](../practise/Day21.hs) | **Run Tests:** `./tests/run_day.sh 21`

0. **Predict Before Running:**
   - What does `[(+1), (*10)] <*> [1, 2]` vs `ZipList [(+1), (*10)] <*> ZipList [1, 2]` evaluate to?
   - What happens to `pure id <*> ZipList [1, 2, 3]` if `pure x = ZipList [x]` instead of `ZipList (repeat x)`?
   <details>
   <summary>Prediction Answers</summary>

   - `[2, 3, 10, 20]` (Cartesian product) vs `ZipList [2, 20]` (pairwise).
   - It truncates to `ZipList [1]`, breaking the Applicative Identity law!

   </details>

1. **Implement `Applicative` Instances:** Write `Functor` and `Applicative` instances from scratch for:
   - `data Box a = Box a`
   - `data Result e a = Err e | Ok a`
   - `newtype ZipList a = ZipList [a]` (verify `pure id <*> ZipList [1,2,3] == ZipList [1,2,3]`)
   - `data Tree a = Empty | Node a (Tree a) (Tree a)` (Wait: think about what `Tree` `Applicative` does: zip-style nodewise vs `Empty` truncation, or `LTree`!)
2. **Accumulating Validation (Non-Monadic!):** Define `data Val err a = Invalid [err] | Valid a`. Write an `Applicative` instance that **combines all errors** from both sides when both fail (`Invalid e1 <*> Invalid e2 = Invalid (e1 ++ e2)`). Explain why a `Monad` cannot do this!
3. **Combinator Practice:**
   - Implement `mySequenceA :: Applicative f => [f a] -> f [a]` using `foldr` and `liftA2 (:)` (or `(:)` with `<$>` and `<*>`).
   - Use `mySequenceA` to evaluate `[Just 1, Just 2, Just 3]` and `[Just 1, Nothing, Just 3]`.
4. **Debug the Broken Code:** Fix the `Val` `Applicative` bug (why does it drop the second error?):
   ```haskell
   instance Applicative (Val err) where
     pure = Valid
     Invalid e1 <*> _          = Invalid e1
     _          <*> Invalid e2 = Invalid e2
     Valid f    <*> Valid x    = Valid (f x)
   ```
   <details>
   <summary>Debug Fix</summary>

   - Placing `Invalid e1 <*> _ = Invalid e1` **first** short-circuits before checking if the second argument is also `Invalid e2`! Put `Invalid e1 <*> Invalid e2 = Invalid (e1 ++ e2)` as the **first** equation.

   </details>

- **Edge Cases to Test:** `Invalid` on *both* sides (`e1 ++ e2`), `mySequenceA [] == pure []`, and `pure id <*> t == t` on uneven `Tree`s.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> [(+1), (*2)] <*> [10, 20]
[11,21,20,40]
> mySequenceA [Just 1, Just 2, Just 3]
Just [1,2,3]
> mySequenceA [Just 1, Nothing, Just 3]
Nothing
> Valid (,) <*> Invalid ["bad name"] <*> Invalid ["bad age"]
Invalid ["bad name","bad age"]
```

</details>

<details>
<summary>Solutions</summary>

1. **`Applicative` Instances:**
   ```haskell
   data Box a = Box a deriving (Show, Eq)
   instance Functor Box where
     fmap f (Box x) = Box (f x)
   instance Applicative Box where
     pure = Box
     Box f <*> Box x = Box (f x)

   data Result e a = Err e | Ok a deriving (Show, Eq)
   instance Functor (Result e) where
     fmap _ (Err e) = Err e
     fmap f (Ok x)  = Ok (f x)
   instance Applicative (Result e) where
     pure = Ok
     Err e <*> _   = Err e
     Ok f  <*> res = fmap f res

   newtype ZipList a = ZipList [a] deriving (Show, Eq)
   instance Functor ZipList where
     fmap f (ZipList xs) = ZipList (map f xs)
   instance Applicative ZipList where
     pure x = ZipList (repeat x)
     ZipList fs <*> ZipList xs = ZipList (zipWith ($) fs xs)

   data Tree a = Empty | Node a (Tree a) (Tree a) deriving (Show, Eq)
   instance Functor Tree where
     fmap _ Empty        = Empty
     fmap f (Node x l r) = Node (f x) (fmap f l) (fmap f r)
   instance Applicative Tree where
     pure x = Node x (pure x) (pure x)
     Empty <*> _                    = Empty
     _ <*> Empty                    = Empty
     Node f fl fr <*> Node x xl xr  = Node (f x) (fl <*> xl) (fr <*> xr)
   ```
2. **Accumulating Validation (`Val`):**
   ```haskell
   data Val err a = Invalid [err] | Valid a deriving (Show, Eq)
   instance Functor (Val err) where
     fmap _ (Invalid es) = Invalid es
     fmap f (Valid x)    = Valid (f x)
   instance Applicative (Val err) where
     pure = Valid
     Invalid e1 <*> Invalid e2 = Invalid (e1 ++ e2)
     Invalid e1 <*> _          = Invalid e1
     _          <*> Invalid e2 = Invalid e2
     Valid f    <*> Valid x    = Valid (f x)
   ```
   **Why `Monad` cannot do this:** `(>>=) :: Val err a -> (a -> Val err b) -> Val err b` can only produce a `Val err b` by passing an `a` into the continuation `k`. If the left side is `Invalid e1`, there is no `a` to pass to `k`, so `(>>=)` must short-circuit with `Invalid e1` and can never inspect errors from the second computation.
3. **Combinator Practice:**
   ```haskell
   mySequenceA :: Applicative f => [f a] -> f [a]
   mySequenceA = foldr (\fx acc -> (:) <$> fx <*> acc) (pure [])
   -- mySequenceA [Just 1, Just 2, Just 3]   == Just [1,2,3]
   -- mySequenceA [Just 1, Nothing, Just 3] == Nothing
   ```

**Alternative Solutions (Direct Recursion, without `foldr`/`repeat`/`zipWith`):**
```haskell
mySequenceARec :: Applicative f => [f a] -> f [a]
mySequenceARec []       = pure []
mySequenceARec (fx:fxs) = (:) <$> fx <*> mySequenceARec fxs

repeatRec :: a -> [a]
repeatRec x = x : repeatRec x

zipWithRec :: (a -> b -> c) -> [a] -> [b] -> [c]
zipWithRec f (a:as) (b:bs) = f a b : zipWithRec f as bs
zipWithRec _ _      _      = []
-- Use repeatRec and zipWithRec inside Applicative ZipList
```

</details>
