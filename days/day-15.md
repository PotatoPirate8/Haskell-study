[← Day 14](day-14.md) | [Index](../README.md) | [Day 16 →](day-16.md)

# Day 15 — Applicative Functors (`pure`, `(<*>)`, `(<$>)`, `ZipList`, `Maybe`, `[]`, `IO`)

- **Phase:** 3 — Graphs & Applicatives
- **Syllabus:** Week 10 (`Haskell_Lecture_26.pdf`)
- **Slides & PDFs:** [Haskell_Lecture_26.pdf](../slides/Week%2010%20Lectures/Haskell_Lecture_26.pdf)
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) (§5.4)
- **Target Time:** 1.5–2 hours

---

## 1. Reading Material

- **Course Notes:** [Haskell_Lecture_26.pdf](../slides/Week%2010%20Lectures/Haskell_Lecture_26.pdf) (*Applicative Functors*).
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md §5.4](../SYNTAX_AND_TECHNIQUES.md#54-applicative-controlapplicative-w10-l26).
- **Supplementary Reading (Optional):**
  - *Programming in Haskell* (Hutton, 2nd ed.): Ch. 12 (§12.2 Applicatives).
  - *Learn You a Haskell*: Ch. 11 (*Functors, Applicative Functors and Monoids*).

---

## 2. How It Works

### Why `Functor` Alone Is Not Enough
`fmap` maps a plain function `(a -> b)` over a functor `f a`. If you map a 2-argument function like `(+)` or `(*)` over `Just 3`:
```haskell
fmap (*) (Just 3)    -- :: Num a => Maybe (a -> a)   --> Just (3 *)
fmap (*) [1, 2, 3]   -- :: Num a => [a -> a]        --> [(*1), (*2), (*3)]
```
You now have a **function trapped inside a functor** (`f (a -> b)`). `fmap` has no way to apply `Just (3 *)` to `Just 5`!

### The `Applicative` Typeclass (`Control.Applicative`)
```haskell
import Control.Applicative

class Functor f => Applicative f where
  pure  :: a -> f a
  (<*>) :: f (a -> b) -> f a -> f b

(<$>) :: Functor f => (a -> b) -> f a -> f b
f <$> x = fmap f x
```
- **Superclass constraint:** Every `Applicative` must already be a `Functor`.
- **`pure`:** Wraps a plain value in the minimal/default context.
- **`(<*>)` ("ap"):** Takes a wrapped function `f (a -> b)` and a wrapped value `f a`, returning `f b`. Left-associative, precedence `4` (same as `<$>`!).
- **Applicative Style:** `f <$> x <*> y <*> z` applies a pure $n$-argument function `f` across $n$ wrapped arguments:
  ```haskell
  (+) <$> Just 3 <*> Just 5          -- Just 8
  (++) <$> Just "john" <*> Just "ny" -- Just "johnny"
  Just (+3) <*> Nothing              -- Nothing
  Nothing <*> Just 5                 -- Nothing
  ```

### Standard `Applicative` Instances (Lecture 26)
1. **`Maybe` (short-circuiting optionality / form validation):**
   ```haskell
   data Form = Form
     { age      :: Maybe Int
     , income   :: Maybe Double
     , expenses :: Maybe Double
     } deriving Show

   calculateSavings :: Form -> Maybe Double
   calculateSavings form =
     (\_ i e -> i - e) <$> age form <*> income form <*> expenses form
   -- Returns Nothing if ANY field is Nothing!
   ```
2. **Lists `[]` (non-determinism / Cartesian product):**
   ```haskell
   instance Applicative [] where
     pure x    = [x]
     fs <*> xs = [f x | f <- fs, x <- xs]
   ```
   Every function in `fs` is applied to every value in `xs`:
   ```haskell
   (*) <$> [2, 5, 10] <*> [8, 10, 11]
   -- [16,20,22,40,50,55,80,100,110]
   ```
3. **`IO` (sequential side-effectful execution):**
   ```haskell
   -- Runs first action to get a function, second action to get an argument:
   (++) <$> getLine <*> getLine
   (,)  <$> (putStr "Name: " >> getLine) <*> (putStr "Age: " >> (readLn :: IO Int))
   ```
4. **`ZipList` (pairwise zipping, from `Control.Applicative`):**
   ```haskell
   instance Applicative ZipList where
     pure x = ZipList (repeat x)
     ZipList fs <*> ZipList xs = ZipList (zipWith ($) fs xs)
   ```
   - `Control.Applicative.ZipList` has **no `Show` instance**—unwrap with `getZipList :: ZipList a -> [a]`.
   - `pure x` uses `repeat x` (an infinite stream!) so zipping with any finite list does not truncate it:
     ```haskell
     getZipList $ (+) <$> ZipList [1,2,3] <*> ZipList [100,100..]  -- [101,102,103]
     getZipList $ (,,) <$> ZipList "dog" <*> ZipList "cat" <*> ZipList "rat"
     -- [('d','c','r'),('o','a','a'),('g','t','t')]
     ```

### Key Tricks & Pitfalls
- **`Tree` `Applicative` Identity Law trap (`Day21.hs`):** If you implement `Applicative` for `data Tree a = Empty | Node a (Tree a) (Tree a)` with zip-style `(<*>)`, `pure x` **must** be an infinite tree (`let t = Node x t t in t`), NOT `Node x Empty Empty`! Otherwise `pure id <*> Node 1 (Node 2 Empty Empty) Empty` would truncate the left child and violate `pure id <*> v == v`!
- **`Result e` vs `Val err` (`Day21.hs`):**
  - `Result e a` (`Err e | Ok a`) short-circuits on the **first** error (`Err e1 <*> Err e2 == Err e1`).
  - `Val err a` (`Invalid [err] | Valid a`) **accumulates** errors when both sides fail (`Invalid e1 <*> Invalid e2 == Invalid (e1 ++ e2)`).
- **`(,,)` tuple constructor:** `(,)` builds pairs and `(,,)` builds 3-tuples, making `(,,) <$> x <*> y <*> z` a clean way to zip or combine three applicatives.
- **Kind `* -> *` requirement:** Like `Functor`, `Applicative` expects a type constructor of kind `* -> *`, so `instance Applicative (Result e)` and `instance Applicative (Val err)` fix the error type parameter.

---

## 3. Practice Questions

> **Starter File:** [Day21.hs](../practise/Day21.hs) | **Run Tests:** `./tests/run_day.sh 21` (**Direct Match**)

0. **Predict Before Running:** Without opening GHCi, predict the output of:
   - `[(*0), (+100), (^2)] <*> [1, 2, 3 :: Int]`
   - `getZipList $ max <$> ZipList [1, 2, 3, 4, 5, 3] <*> ZipList [5, 3, 1, 2 :: Int]`
   - `pure (+) <*> Just 3 <*> Nothing :: Maybe Int`
   - `mySequenceA [Just 1, Nothing, Just 3 :: Maybe Int]`
   <details>
   <summary>Prediction Answers</summary>

   - `[0, 0, 0, 101, 102, 103, 1, 4, 9]` (Cartesian product: every function applied to `[1,2,3]`).
   - `[5, 3, 3, 4]` (`zipWith max` truncates to shorter length 4).
   - `Nothing` (short-circuits).
   - `Nothing` (applicative `(:)` across `[Just 1, Nothing, Just 3]` hits `Nothing`).

   </details>

1. **Standard & Error-Accumulating Instances (`Day21.hs`):** Implement `Functor` and `Applicative` for:
   - `Box a`
   - `Result e a` (short-circuiting on first `Err`)
   - `ZipList a` (pairwise zipping with `repeat` in `pure`)
   - `Tree a` (infinite `pure` + structural zipping in `(<*>)`)
   - `Val err a` (accumulating `[err]` with `(++)` when both sides are `Invalid`)
2. **`mySequenceA` (`Day21.hs`):** Implement `mySequenceA :: Applicative f => [f a] -> f [a]` using `pure`, `(<$>)`, and `(<*>)` (without `Prelude.sequenceA`).
3. **`Form` & `IO` Applicative Style (GHCi Drill):** Define Lecture 26's `Form` record and `calculateSavings :: Form -> Maybe Double`, plus a small `readPair :: IO (String, Int)` using `(<$>)`, `(<*>)`, `(>>)`, `getLine`, and `readLn`.
4. **Debug the Broken Code:** Fix both issues in the snippet below:
   ```haskell
   data Tree a = Empty | Node a (Tree a) (Tree a) deriving (Show, Eq)

   instance Functor Tree where
     fmap _ Empty        = Empty
     fmap f (Node x l r) = Node (f x) (fmap f l) (fmap f r)

   instance Applicative Tree where
     pure x = Node x Empty Empty
     Empty <*> _ = Empty
     _ <*> Empty = Empty
     Node f fl fr <*> Node x xl xr = Node (f x) (fl <*> xl) (fr <*> xr)

   badZip = (+) <$> ZipList [1,2] <*> ZipList [10,20]
   ```
- **Edge Cases to Test:** `Err "e1" <*> Err "e2"` (keeps `"e1"`); `Invalid ["a"] <*> Invalid ["b"]` (keeps `["a","b"]`); `mySequenceA [] :: Maybe [Int]` (`Just []`); `pure id <*> Node 1 (Node 2 Empty Empty) Empty == Node 1 (Node 2 Empty Empty) Empty`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> :l practise/Day21.hs
> (+) <$> Box (3 :: Int) <*> Box 4
Box 7
> (Err "e1" <*> Err "e2") :: Result String Int
Err "e1"
> Valid (,) <*> Invalid ["bad name"] <*> Invalid ["bad age"] :: Val String (String, String)
Invalid ["bad name","bad age"]
> pure id <*> Node (1 :: Int) (Node 2 Empty Empty) Empty
Node 1 (Node 2 Empty Empty) Empty
> mySequenceA [Just (1 :: Int), Just 2, Just 3]
Just [1,2,3]
> mySequenceA [Just (1 :: Int), Nothing, Just 3]
Nothing
```

</details>

<details>
<summary>Solutions</summary>

1. **`Day21.hs` Instances:**
   ```haskell
   instance Functor Box where
     fmap f (Box x) = Box (f x)
   instance Applicative Box where
     pure = Box
     Box f <*> Box x = Box (f x)

   instance Functor (Result e) where
     fmap _ (Err e) = Err e
     fmap f (Ok x)  = Ok (f x)
   instance Applicative (Result e) where
     pure = Ok
     Err e <*> _     = Err e
     _     <*> Err e = Err e
     Ok f  <*> Ok x  = Ok (f x)

   instance Functor ZipList where
     fmap f (ZipList xs) = ZipList (map f xs)
   instance Applicative ZipList where
     pure x = ZipList (repeat x)
     ZipList fs <*> ZipList xs = ZipList (zipWith ($) fs xs)

   instance Functor Tree where
     fmap _ Empty        = Empty
     fmap f (Node x l r) = Node (f x) (fmap f l) (fmap f r)
   instance Applicative Tree where
     pure x = let t = Node x t t in t
     Empty        <*> _            = Empty
     _            <*> Empty        = Empty
     Node f fl fr <*> Node x xl xr = Node (f x) (fl <*> xl) (fr <*> xr)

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
2. **`mySequenceA`:**
   ```haskell
   mySequenceA :: Applicative f => [f a] -> f [a]
   mySequenceA []     = pure []
   mySequenceA (x:xs) = (:) <$> x <*> mySequenceA xs
   ```
3. **`Form` & `IO` Applicative Style:**
   ```haskell
   data Form = Form
     { age      :: Maybe Int
     , income   :: Maybe Double
     , expenses :: Maybe Double
     } deriving Show

   calculateSavings :: Form -> Maybe Double
   calculateSavings form =
     (\_ i e -> i - e) <$> age form <*> income form <*> expenses form

   readPair :: IO (String, Int)
   readPair = (,) <$> (putStr "Name: " >> getLine)
                  <*> (putStr "Age: "  >> readLn)
   ```
4. **Debug Fixes:**
   - Replace `pure x = Node x Empty Empty` with `pure x = let t = Node x t t in t` so `pure id <*> t == t` holds for trees of any depth.
   - `Control.Applicative.ZipList` has no `Show` instance (and `ZipList` must be imported from `Control.Applicative`); wrap with `getZipList` to print: `getZipList $ (+) <$> ZipList [1,2] <*> ZipList [10,20]`.

</details>
