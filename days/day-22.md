[← Day 21](day-21.md) | [Index](../README.md) | [Day 23 →](day-23.md)

# Day 22 — `type` vs `newtype` vs `data`, `Monoid` Laws/Instances & `Data.Ix`

- **Phase:** 4 — Proofs, Laziness, Lambda Calculus, CEK Machine, I/O & Monoids
- **Syllabus:** Week 12 (Lecture 33)
- **Slides & PDFs:** [Haskell_Lecture_33.pdf](../slides/Week%2012%20Lectures/Haskell_Lecture_33.pdf)
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) (§§4.2, 5.1, 5.5)
- **Target Time:** 1.5–2 hours

---

## 1. Reading Material

- **Course Slides:** [Haskell_Lecture_33.pdf](../slides/Week%2012%20Lectures/Haskell_Lecture_33.pdf) (`type` vs `newtype` vs `data`, `Monoid` class & laws, `[a]`, `Sum`/`Product`, `Any`/`All`, `Ordering`, `Maybe a`, and Slide 27 `Data.Ix` tuple instances).
- **Supplementary Reading (Optional):**
  - *Learn You a Haskell for Great Good!* (LYAH): Ch. 11 (*Functors, Applicative Functors and Monoids* — Monoids section).

---

## 2. How It Works

### `type` vs `newtype` vs `data`
Lecture 33 opens by distinguishing Haskell's three type-declaration keywords:

| Keyword | Purpose | Restrictions & Rules | Example |
|---|---|---|---|
| `type` | Type **synonym** (alias) | Completely interchangeable with original type (**no** type safety); **cannot** partially apply; **cannot** be recursive | `type IntList = [Int]` |
| `newtype` | Distinct **wrapper** around an existing type | **Exactly 1 constructor and 1 field**; zero runtime overhead; exists to attach **new typeclass instances** | `newtype CharList = CharList { getCharList :: [Char] }` |
| `data` | Brand-new **algebraic data type** | **Any** number of constructors and fields; supports sum/product types & recursion | `data Profession = Fighter \| Archer \| Accountant` |

Because `Int` can form a monoid under both `(+)` and `(*)`, and `Bool` can form a monoid under both `(||)` and `(&&)`, `Data.Monoid` uses `newtype` wrappers (`Sum`, `Product`, `Any`, `All`) so each wrapper gets its own `Monoid` instance!

### The `Monoid` Typeclass & Laws (`Data.Monoid`)
A **monoid** is a concrete type `m` (kind `*`) equipped with an **associative** binary operation and an **identity element**:
```haskell
import Data.Monoid

class Semigroup m => Monoid m where   -- in GHC 8.4+ / 9.6, Semigroup is a superclass
  mempty  :: m
  mappend :: m -> m -> m              -- default: mappend = (<>)
  mconcat :: [m] -> m
  mconcat = foldr mappend mempty
```
*(In Lecture 33 slides, `mappend` is taught alongside the modern operator `(<>)`.)*

**The 3 Monoid Laws** (must hold for every valid instance):
1. **Left identity:** `mempty <> x == x` (equivalently `mempty \`mappend\` x == x`)
2. **Right identity:** `x <> mempty == x`
3. **Associativity:** `(x <> y) <> z == x <> (y <> z)`

> [!NOTE]
> **GHC 9.6 Superclass Rule:** If you write a custom `instance Monoid MyType`, GHC 9.6 requires `instance Semigroup MyType where (<>) = ...` first, and then `instance Monoid MyType where mempty = ...` (`mappend` defaults to `(<>)`).

### Standard `Monoid` Instances

| Type | `mempty` | `mappend` / `(<>)` | Unwrapper / Key Usage |
|---|---|---|---|
| `[a]` | `[]` | `(++)` | Note `instance Monoid [a]`, **not** `Monoid []` (`Monoid` requires kind `*`) |
| `Sum a` (`Num a =>`) | `Sum 0` | `Sum (x + y)` | `getSum . mconcat . map Sum $ [1,2,3]` $\to$ `6` |
| `Product a` (`Num a =>`) | `Product 1` | `Product (x * y)` | `getProduct . mconcat . map Product $ [3,4,2]` $\to$ `24` |
| `Any` | `Any False` | `Any (x \|\| y)` | `getAny . mconcat . map Any $ [False, True]` $\to$ `True` |
| `All` | `All True` | `All (x && y)` | `getAll . mconcat . map All $ [True, False]` $\to$ `False` |
| `Ordering` | `EQ` | `LT <> _ = LT`, `EQ <> y = y`, `GT <> _ = GT` | Left-biased tie-breaking (`compare a b <> compare c d`) |
| `Maybe a` (`Monoid a =>`) | `Nothing` | `Just x <> Just y = Just (x <> y)`; `Nothing` is identity | `Just (Sum 3) <> Just (Sum 4)` $\to$ `Just (Sum 7)` |

### `Data.Ix` (Lecture 33 Slide 27)
`Data.Ix` maps ordered index ranges (used by `Data.Array` and `Data.Graph`) to contiguous `Int` offsets:
```haskell
class Ord a => Ix a where
  range   :: (a, a) -> [a]
  index   :: (a, a) -> a -> Int
  inRange :: (a, a) -> a -> Bool

rangeSize :: Ix a => (a, a) -> Int
rangeSize (l, u) = index (l, u) u + 1
```
For pairs `(Ix a, Ix b) => Ix (a, b)`:
- `range ((l, l'), (u, u'))` generates pairs in **row-major** order: `[(i, i') | i <- range (l, u), i' <- range (l', u')]`.
- `index ((l, l'), (u, u')) (i, i') = index (l, u) i * rangeSize (l', u') + index (l', u') i'`.
- `inRange ((l, l'), (u, u')) (i, i') = inRange (l, u) i && inRange (l', u') i'`.

### Key Tricks for Today's Practice
- **Multi-key sorting in one line with `Ordering`:** Chain `compare` results using `(<>)` or `mconcat`: the first non-`EQ` comparison wins, and ties automatically fall through to the next criterion!
- **Why `Sum 3 + Sum 4` fails:** `Sum` does **not** implement `Num`; combine `Sum` values with `(<>)` / `mappend`, then unwrap with `getSum`.
- **Ambiguous `mempty`:** Typing `mempty` alone in GHCi has type `Monoid a => a`. Give a concrete type: `mempty :: [Int]` or `getSum mempty :: Int`.
- **Single-pass multi-metric aggregation:** Tuples `(m1, m2, ...)` of monoids are automatically monoids (`(Sum x, Product x, Any ..., All ...)`), so `mconcat` computes all four metrics in one pass!

---

## 3. Practice Questions

> **Self-Contained Week 12 Drills** *(No `practise/` stub test applies today.)*
>
> [!WARNING]
> **`practise/Day22.hs` and `tests/TestDay22.hs` are OUT OF SCOPE:** They belong to an older misaligned syllabus covering *Monadic Parsing* (`Parser a`, `Alternative`), which is **not** part of COMP2312 Weeks 1–12. Create a fresh `/tmp/Day22Monoids.hs` (or `MonoidDrills.hs`) and run the self-contained drills below in GHCi with `:set -Wall`.

0. **Predict Before Running:** Without running GHCi, predict the result of:
   - `LT <> GT` and `EQ <> GT <> LT`
   - `getAny mempty` and `getAll mempty`
   - `Just (Sum 3) <> Nothing` and `Just LT <> Just GT`
   - `range ((1,1), (2,3 :: Int))` and `index ((1,1), (3,4 :: Int)) (2,3)`
   <details>
   <summary>Prediction Answers</summary>

   - `LT <> GT` $\to$ `LT` (leftmost non-`EQ` wins); `EQ <> GT <> LT` $\to$ `GT`.
   - `getAny mempty` $\to$ `False`; `getAll mempty` $\to$ `True`.
   - `Just (Sum 3) <> Nothing` $\to$ `Just (Sum {getSum = 3})`; `Just LT <> Just GT` $\to$ `Just LT` (uses `Ordering`'s `Monoid` instance inside `Maybe`).
   - `range ((1,1), (2,3))` $\to$ `[(1,1),(1,2),(1,3),(2,1),(2,2),(2,3)]`; `index ((1,1), (3,4)) (2,3)` $\to$ `1 * 4 + 2 = 6`.

   </details>

1. **Multi-Key Sorting with `Ordering`:** Given:
   ```haskell
   data Student = Student { sName :: String, sGrade :: Int, sAge :: Int }
     deriving (Show, Eq)
   ```
   Use `Data.List.sortBy` and the `Ordering` monoid (`mconcat` or `<>`) to write `sortStudents :: [Student] -> [Student]` sorting by:
   1. Highest `sGrade` first (descending),
   2. Youngest `sAge` first (ascending) on grade ties,
   3. Alphabetical `sName` (ascending) if both grade and age tie.

2. **Tuple Monoid Aggregation (`Sum`, `Product`, `Any`, `All`):** Write `aggStats :: [Int] -> (Int, Int, Bool, Bool)` using `mconcat` (not explicit recursion or separate passes) returning:
   `(sum of elements, product of elements, any element > 10, all elements > 0)`.

3. **`Maybe` Monoid & Custom `newtype`:**
   - Write `mergeOptional :: Monoid a => [Maybe a] -> Maybe a` and test it on `[Nothing, Just (Sum 4), Nothing, Just (Sum 6)]`.
   - Define `newtype MaxInt = MaxInt { getMaxInt :: Int } deriving (Eq, Ord, Show)` with `Semigroup` and `Monoid` instances (using `max` and `minBound`), and verify all **3 Monoid laws** on sample values `MaxInt (-5)`, `MaxInt 0`, `MaxInt 42`.
   - Explain in 2 sentences why `newtype` is rejected by GHC for `newtype Bad = Bad Int Int`, and why subtraction on `Int` cannot form a lawful `Monoid`.

4. **`Data.Ix` 2D Grid Indexing:** Using `Data.Ix`, write:
   - `safeIndex :: Ix a => (a, a) -> a -> Maybe Int` (returns `Nothing` if `not (inRange bounds ix)`, avoiding runtime crash).
   - `coordTable :: (Int, Int) -> (Int, Int) -> [((Int, Int), Int)]` mapping every `(r, c)` in `range (lo, hi)` to its row-major flat `index`.

5. **Debug the Error:** Fix all compiler/type errors in this broken script (check with `ghc -Wall -Werror`):
   ```haskell
   import Data.Monoid

   newtype PairWrap a = PairWrap a a deriving (Show)

   instance Monoid [] where
     mempty  = []
     mappend = (++)

   badSum = getSum (Sum (3 :: Int) + Sum (4 :: Int))

   newtype MinInt = MinInt { getMinInt :: Int } deriving (Show)
   instance Monoid MinInt where
     mempty = MinInt maxBound
     mappend (MinInt a) (MinInt b) = MinInt (min a b)
   ```

- **Edge Cases to Test:**
  - `aggStats []` returns `(0, 1, False, True)` (note empty `All` is `True` and empty `Product` is `1`!).
  - `mergeOptional ([] :: [Maybe (Sum Int)])` and `mergeOptional [Nothing, Nothing]` both return `Nothing`.
  - `safeIndex ((0, 0), (2, 2 :: Int)) (3, 0)` returns `Nothing`; `rangeSize ((1, 1), (0, 5 :: Int))` (inverted bounds—what does `range` return?).

<details>
<summary>GHCi Verification Checks</summary>

```ghci
:set -Wall
> sortStudents [Student "Zoe" 85 20, Student "Ali" 90 21, Student "Ben" 90 19, Student "Amy" 90 19]
[Student {sName = "Amy", sGrade = 90, sAge = 19},Student {sName = "Ben", sGrade = 90, sAge = 19},Student {sName = "Ali", sGrade = 90, sAge = 21},Student {sName = "Zoe", sGrade = 85, sAge = 20}]
> aggStats [1, 5, 12]
(18,60,True,True)
> aggStats []
(0,1,False,True)
> mergeOptional [Nothing, Just (Sum (4 :: Int)), Nothing, Just (Sum 6)]
Just (Sum {getSum = 10})
> safeIndex ((1, 1 :: Int), (3, 4)) (2, 3)
Just 6
> safeIndex ((1, 1 :: Int), (3, 4)) (4, 1)
Nothing
```

</details>

<details>
<summary>Solutions</summary>

1. **`sortStudents`:**
   ```haskell
   import Data.List (sortBy)

   data Student = Student { sName :: String, sGrade :: Int, sAge :: Int }
     deriving (Show, Eq)

   sortStudents :: [Student] -> [Student]
   sortStudents = sortBy (\a b ->
     mconcat
       [ compare (sGrade b) (sGrade a)
       , compare (sAge a)   (sAge b)
       , compare (sName a)  (sName b)
       ])
   ```

2. **`aggStats`:**
   ```haskell
   import Data.Monoid (Sum(..), Product(..), Any(..), All(..))

   aggStats :: [Int] -> (Int, Int, Bool, Bool)
   aggStats xs =
     let (s, p, a, l) = mconcat
           [(Sum x, Product x, Any (x > 10), All (x > 0)) | x <- xs]
     in (getSum s, getProduct p, getAny a, getAll l)
   ```

3. **`mergeOptional`, `MaxInt`, & Conceptual Explanations:**
   ```haskell
   mergeOptional :: Monoid a => [Maybe a] -> Maybe a
   mergeOptional = mconcat

   newtype MaxInt = MaxInt { getMaxInt :: Int }
     deriving (Eq, Ord, Show)

   instance Semigroup MaxInt where
     MaxInt a <> MaxInt b = MaxInt (max a b)

   instance Monoid MaxInt where
     mempty = MaxInt minBound
   ```
   - *Laws check:* `mempty <> x = MaxInt (max minBound x) = x`, `x <> mempty = MaxInt (max x minBound) = x`, and `max (max a b) c == max a (max b c)`.
   - *Why `newtype Bad = Bad Int Int` fails:* `newtype` requires **exactly one constructor with one field** so the wrapper can be erased at runtime.
   - *Why subtraction fails `Monoid` laws:* `(5 - 3) - 2 = 0 /= 4 = 5 - (3 - 2)` (not associative), and `0 - 5 = -5 /= 5` (no left identity).

4. **`Data.Ix` helpers:**
   ```haskell
   import Data.Ix (Ix(..))

   safeIndex :: Ix a => (a, a) -> a -> Maybe Int
   safeIndex bounds ix
     | inRange bounds ix = Just (index bounds ix)
     | otherwise         = Nothing

   coordTable :: (Int, Int) -> (Int, Int) -> [((Int, Int), Int)]
   coordTable lo hi = [(p, index (lo, hi) p) | p <- range (lo, hi)]
   ```

5. **Debug the Error (Fixed):**
   - `PairWrap` has 2 fields $\to$ must use `data`, not `newtype` (or wrap a tuple `newtype PairWrap a = PairWrap (a, a)`).
   - `instance Monoid []` has kind `* -> *` $\to$ write `instance Monoid [a]` (and note `[a]` already has a `Monoid` instance in `Prelude`/`Data.Monoid`, so don't redefine it!).
   - `Sum` has no `Num` instance $\to$ use `<>` (or `mappend`), not `+`.
   - `MinInt` needs `instance Semigroup MinInt` in GHC 9.6 before `instance Monoid MinInt`.

   ```haskell
   data PairWrap a = PairWrap a a deriving (Show)

   goodSum :: Int
   goodSum = getSum (Sum (3 :: Int) <> Sum (4 :: Int))

   newtype MinInt = MinInt { getMinInt :: Int } deriving (Show)

   instance Semigroup MinInt where
     MinInt a <> MinInt b = MinInt (min a b)

   instance Monoid MinInt where
     mempty = MinInt maxBound
   ```

</details>
