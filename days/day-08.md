[← Day 07](day-07.md) | [Index](../README.md) | [Day 09 →](day-09.md)

# Day 08 — Type Synonyms (`type`), Algebraic Data Types (`data`), Records & Recursive Types

- **Phase:** 2 — Higher-Order Functions, ADTs, Typeclasses, Trees & Zippers
- **Syllabus:** Week 6 (Lectures 16–18)
- **Slides & PDFs:** [Haskell_Lecture_16.pdf](../slides/Week%206%20Lectures/Haskell_Lecture_16.pdf), [Haskell_Lecture_17.pdf](../slides/Week%206%20Lectures/Haskell_Lecture_17.pdf), [Haskell_Lecture_18.pdf](../slides/Week%206%20Lectures/Haskell_Lecture_18.pdf)
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) (§§4.2, 4.3)
- **Target Time:** 2 hours

---

## 1. Reading Material

- **Course Slides:**
  - [Haskell_Lecture_16.pdf](../slides/Week%206%20Lectures/Haskell_Lecture_16.pdf) — `type` synonyms, parameterised synonyms, no partial application, no recursion, no type safety (`Celsius`/`Fahrenheit`).
  - [Haskell_Lecture_17.pdf](../slides/Week%206%20Lectures/Haskell_Lecture_17.pdf) — `data` declarations, nullary & field constructors, uppercase rule, constructors as functions, same-name convention, `deriving (Show)`, record syntax, type parameters (`Maybe a`), avoiding over-parameterisation.
  - [Haskell_Lecture_18.pdf](../slides/Week%206%20Lectures/Haskell_Lecture_18.pdf) — Recursive ADTs (`MyList a`, Peano `Nat`, `Expr` AST + `eval`, `Tree`/`BinTree`), mutually recursive types (`EvenList`/`OddList`).
- **Supplementary Reading (Optional):**
  - *Programming in Haskell* (Hutton, 2nd ed.): Ch. 8 (§§8.1–8.4).
  - *Learn You a Haskell for Great Good!* (LYAH): Ch. 7 (*Making Our Own Types and Typeclasses*, *Record syntax*, *Type parameters*, *Recursive data structures*).

---

## 2. How It Works

### Type Synonyms (`type`)
`type NewName = ExistingType` creates a **pure alias**—the compiler treats both names as identical:
```haskell
type Pos = (Int, Int)
type Assoc k v = [(k, v)]

moveRight :: Pos -> Pos
moveRight (x, y) = (x + 1, y)
```
*(Slide note: Lecture 16 p.8 wrote `moveRight x y = ...` without tuple parens; `Pos` is a single pair argument `(x, y)`.)*

**Three Crucial Restrictions of `type`:**
1. **No type safety:** `type Celsius = Double` and `type Fahrenheit = Double` let you add `tempC + tempF` without any compiler error! Use `data` (or `newtype`) for distinct types.
2. **No partial application:** `type IntAssoc = Assoc Int` is invalid; supply all parameters (`type IntAssoc v = Assoc Int v`).
3. **No recursion:** `type Tree = (Int, [Tree])` fails with a cycle error; recursive types require `data` (or `newtype`).

### Algebraic Data Types (`data`) & Record Syntax
`data` introduces a **brand-new, type-safe** algebraic data type:
```haskell
data Point = Point Float Float deriving (Show)
data Shape = Circle Point Float | Rectangle Point Point deriving (Show)
```
- **Uppercase rule:** Both the type name (`Shape`) and every value constructor (`Circle`, `Rectangle`) must start with an uppercase letter.
- **Same-name convention:** Single-constructor types often reuse the type name for the constructor (`Point` / `Point`, `Car` / `Car`) since types and values occupy separate namespaces.
- **Constructors are functions:** `:t Circle` is `Point -> Float -> Shape`, so `map (Circle (Point 0 0)) [1, 2, 3]` works directly!
- **Record syntax** generates projection functions automatically and supports named construction & matching:
  ```haskell
  data Car = Car { company :: String, model :: String, year :: Int } deriving (Show)
  -- Generated accessors: company :: Car -> String, model :: Car -> String, year :: Car -> Int
  tellCar :: Car -> String
  tellCar (Car {company = c, model = m, year = y}) = c ++ " " ++ m ++ " (" ++ show y ++ ")"
  ```
- **Type parameters (`data Maybe a = Nothing | Just a`):** `Maybe` is a **type constructor** (produces `Maybe Int`, `Maybe String`), not a concrete type. Avoid over-parameterising (`Car a b c`) when concrete types make signatures simpler without needless constraints.

### Recursive & Mutually Recursive Types
Every recursive `data` type needs at least one **non-recursive base constructor** so finite values exist:
- **Peano Naturals (`Nat`):**
  ```haskell
  data Nat = Zero | Succ Nat deriving (Show, Eq)

  addNat :: Nat -> Nat -> Nat
  addNat Zero     m = m
  addNat (Succ n) m = Succ (addNat n m)
  ```
- **Custom List (`List a` / `MyList a`):** `data List a = Nil | Cons a (List a)` processed by structural recursion.
- **Expression AST (`Expr`):** `data Expr = Val Int | Add Expr Expr | Div Expr Expr` evaluated recursively—returning `Either String Int` lets division by zero fail cleanly with `Left "division by zero"`!
- **Mutually Recursive Types (`Lecture 18`):**
  ```haskell
  data EvenList a = EvenEmpty | EvenCons a (OddList a) deriving (Show)
  data OddList a  = OddCons a (EvenList a) deriving (Show)
  -- Example: EvenCons 1 (OddCons 2 EvenEmpty)
  ```

### Key Tricks for Today's Practice
- **`int2nat` on negative integers (`Day06.hs`):** Guard `n <= 0 = Zero` so `int2nat (-5)` returns `Zero` instead of looping forever.
- **`multNat` via `addNat`:** `multNat Zero _ = Zero`; `multNat (Succ n) m = addNat m (multNat n m)`.
- **Exact error string in `evalSafe` (`Day06.hs`):** `TestDay06.hs` checks `evalSafe (Div (Val 10) (Add (Val 2) (Val (-2)))) == Left "division by zero"`. Propagate `Left err` from either sub-expression before checking `Right 0`!
- **Why `newtype Celsius = C Double` works in `Day06.hs`:** Unlike `type`, `newtype` wraps a single-constructor, single-field type with full type safety (`Celsius` cannot mix with `Fahrenheit` or `Double`).

---

## 3. Practice Questions

> **Starter File:** [Day06.hs](../practise/Day06.hs) | **Run Tests:** `./tests/run_day.sh 06` + self-contained record syntax & `EvenList`/`OddList` GHCi drills.

0. **Predict Before Running:** Predict the result (or compiler error) of:
   - `:t Circle` for `data Shape = Circle Point Float | Rectangle Point Point`
   - `type Pair a = (a, a); type Bad = Pair`
   - `type BadList = (Int, [BadList])`
   - `addNat (Succ (Succ Zero)) (Succ Zero)`
   - `EvenCons 1 (OddCons 2 (EvenCons 3 EvenEmpty))` — valid or type error?
   <details>
   <summary>Prediction Answers</summary>

   - `:t Circle` $\rightarrow$ `Point -> Float -> Shape` (constructors are functions).
   - Compile error: `The type synonym 'Pair' should have 1 argument, but has been given none`.
   - Compile error: `Cycle in type synonym declarations`.
   - `Succ (Succ (Succ Zero))`.
   - Type error! `EvenCons 3 EvenEmpty` has type `EvenList Int`, whereas `OddCons 2 ...` expects an `EvenList`—wait: `OddCons` *does* take `EvenList`, so `OddCons 2 (EvenCons 3 EvenEmpty)` is `OddList`, which wait: `EvenCons 3 EvenEmpty` fails? No! `EvenCons` expects `OddList`, NOT `EvenEmpty`! So `EvenCons 3 EvenEmpty` is a type error (`Couldn't match expected type 'OddList Int' with actual type 'EvenList a'`)!

   </details>

1. **Peano Naturals & Safe AST ([Day06.hs](../practise/Day06.hs)):** Implement:
   - `int2nat :: Int -> Nat`, `addNat :: Nat -> Nat -> Nat`, `multNat :: Nat -> Nat -> Nat`
   - `evalSafe :: Expr -> Either String Int` (return `Left "division by zero"` on `Div _ 0` and propagate `Left` errors).
2. **Custom `List a` & `Celsius`/`Fahrenheit` ([Day06.hs](../practise/Day06.hs)):** Implement `toList`, `fromList`, `mapList`, `appendList`, and `toFahrenheit :: Celsius -> Fahrenheit`.
3. **Record Syntax & Mutually Recursive Types (Scratch File / GHCi):**
   - Define `data Car = Car { company :: String, model :: String, year :: Int } deriving (Show, Eq)` and write `tellCar :: Car -> String` using record pattern matching.
   - Define `EvenList a` and `OddList a`, construct a 2-element `EvenList Int`, and write `evenLen :: EvenList a -> Int` / `oddLen :: OddList a -> Int`.
4. **Debug the Broken Code:** Load with `:set -Wall` and fix all errors:
   ```haskell
   type Assoc k v = [(k, v)]
   type IntAssoc = Assoc Int

   data point = point Float Float deriving (Show)

   type Celsius = Double
   type Fahrenheit = Double
   badMix :: Celsius -> Fahrenheit -> Double
   badMix c f = c + f -- refactor using newtype or data so mixing is rejected!
   ```
- **Edge Cases to Test:** `int2nat (-5) == Zero`, `addNat Zero (Succ Zero)`, `evalSafe (Div (Val 10) (Add (Val 2) (Val (-2))))`, `fromList (toList ([] :: [Int]))`, `toFahrenheit (C 100) == F 212.0`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> nat2int (multNat (int2nat 3) (int2nat 4))
12
> int2nat (-5)
Zero
> evalSafe (Div (Val 10) (Add (Val 2) (Val (-2))))
Left "division by zero"
> evalSafe (Div (Val 10) (Val 2))
Right 5
> fromList (mapList (+1) (appendList (toList [1, 2]) (toList [3, 4])))
[2,3,4,5]
> toFahrenheit (C 100)
F 212.0
> tellCar (Car {company = "Ford", model = "Mustang", year = 1967})
"This Ford Mustang was made in 1967"
```

Run automated tests:
```bash
./tests/run_day.sh 06
# Day06: ALL 8 PASSED
```

</details>

<details>
<summary>Solutions</summary>

```haskell
-- Day06.hs
module Day06 where

data Nat = Zero | Succ Nat deriving (Show, Eq)

nat2int :: Nat -> Int
nat2int Zero     = 0
nat2int (Succ n) = 1 + nat2int n

int2nat :: Int -> Nat
int2nat n
  | n <= 0    = Zero
  | otherwise = Succ (int2nat (n - 1))

addNat :: Nat -> Nat -> Nat
addNat Zero     m = m
addNat (Succ n) m = Succ (addNat n m)

multNat :: Nat -> Nat -> Nat
multNat Zero     _ = Zero
multNat (Succ n) m = addNat m (multNat n m)

data Expr = Val Int | Add Expr Expr | Div Expr Expr deriving (Show, Eq)

evalSafe :: Expr -> Either String Int
evalSafe (Val n)   = Right n
evalSafe (Add a b) = case (evalSafe a, evalSafe b) of
  (Left err, _)      -> Left err
  (_, Left err)      -> Left err
  (Right x, Right y) -> Right (x + y)
evalSafe (Div a b) = case (evalSafe a, evalSafe b) of
  (Left err, _)      -> Left err
  (_, Left err)      -> Left err
  (_, Right 0)       -> Left "division by zero"
  (Right x, Right y) -> Right (x `div` y)

data List a = Nil | Cons a (List a) deriving (Show, Eq)

toList :: [a] -> List a
toList []     = Nil
toList (x:xs) = Cons x (toList xs)

fromList :: List a -> [a]
fromList Nil         = []
fromList (Cons x xs) = x : fromList xs

mapList :: (a -> b) -> List a -> List b
mapList _ Nil         = Nil
mapList f (Cons x xs) = Cons (f x) (mapList f xs)

appendList :: List a -> List a -> List a
appendList Nil         ys = ys
appendList (Cons x xs) ys = Cons x (appendList xs ys)

newtype Celsius    = C Double deriving (Show, Eq)
newtype Fahrenheit = F Double deriving (Show, Eq)

toFahrenheit :: Celsius -> Fahrenheit
toFahrenheit (C c) = F (c * 9 / 5 + 32)
```

**Record, Mutual Recursion & Debug Fixes:**
```haskell
data Car = Car { company :: String, model :: String, year :: Int } deriving (Show, Eq)

tellCar :: Car -> String
tellCar (Car {company = c, model = m, year = y}) =
  "This " ++ c ++ " " ++ m ++ " was made in " ++ show y

data EvenList a = EvenEmpty | EvenCons a (OddList a) deriving (Show, Eq)
data OddList a  = OddCons a (EvenList a) deriving (Show, Eq)

evenLen :: EvenList a -> Int
evenLen EvenEmpty       = 0
evenLen (EvenCons _ xs) = 1 + oddLen xs

oddLen :: OddList a -> Int
oddLen (OddCons _ xs) = 1 + evenLen xs

-- Debug fixes:
type Assoc k v = [(k, v)]
type IntAssoc v = Assoc Int v

data Point = Point Float Float deriving (Show)
```

</details>
