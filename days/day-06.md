[← Previous: Day 05](day-05.md) | [Index](../README.md) | [Next: Day 07 →](day-07.md)

# Day 06 — Custom Types, `newtype` & Recursive Types

- **Phase:** 1 — Core Foundations & Fluency
- **Syllabus:** Week 4 (Lectures 10–12, Lab 7–8)
- **Topics:** Defining Types, `newtype`, Recursive Types
- **Target Time:** 1.5–2 hours

---

## 1. Reading Material

- **Course Notes:** Week 4 Lectures 10–12 (Defining Types, `newtype`, Recursive Types) & Lab 7–8.
- **Supplementary Reading (Optional):**
  - *Programming in Haskell* (Hutton): Ch. 8 (Declaring Types and Classes, §§8.1–8.4).
  - *Learn You a Haskell*: Ch. 7 (*Making Our Own Types and Typeclasses*).

---

## 2. How It Works

### `type` vs `data` vs `newtype`
Exams frequently test knowing when to use each declaration:

| Keyword | Purpose | Runtime Overhead | Example |
|---|---|---|---|
| `type` | Type alias (interchangeable with original) | None | `type Name = String` |
| `data` | New algebraic data type (sum & product types, $\ge 0$ constructors, $\ge 0$ fields) | Wrapper box/tag | `data Shape = Circle Double \| Rect Double Double` |
| `newtype` | New distinct type with **exactly 1 constructor and 1 field** | **Zero** (erased at compile time) | `newtype Meters = Meters Double` |

- **Why `newtype`?** Unlike `type`, `newtype` prevents accidentally mixing up units (e.g., `Meters` vs `Seconds`) and lets you define a *different* typeclass instance (like `Sum Int` vs `Product Int` for `Monoid`) without `data`'s runtime allocation cost.

### Recursive Types
A `data` declaration can refer to itself, enabling natural numbers, lists, trees, and expressions:
```haskell
data Nat = Zero | Succ Nat
  deriving (Show, Eq, Ord)

nat2int :: Nat -> Int
nat2int Zero     = 0
nat2int (Succ n) = 1 + nat2int n

addNat :: Nat -> Nat -> Nat
addNat Zero     n = n
addNat (Succ m) n = Succ (addNat m n)
```

### Parameterized & Record Types
```haskell
data Maybe' a = Nothing' | Just' a
data Either' a b = Left' a | Right' b

-- Record syntax auto-generates field selector functions
data Student = Student
  { studentId   :: Int
  , studentName :: String
  } deriving (Show, Eq)
```

### Common Pitfalls
- **Using `type` recursively:** `type Bad = (Int, Bad)` is **illegal** (infinite type alias). Recursive types require `data` or `newtype`.
- **Trying `newtype` with 2 fields or 2 constructors:** `newtype Pair = Pair Int Int` fails to compile—use `data`.
- **Forgetting `deriving (Show)`:** Without `Show`, GHCi cannot print values of your new type.

### Key Tricks for Today's Practice
- **Peano recursion on `Nat`:** Multiply `m * n` by thinking "`(m + 1) * n = n + (m * n)`", so `multNat (Succ m) n = addNat n (multNat m n)`. Guard `int2nat` with `n <= 0 = Zero` so negative numbers terminate.
- **`Either String` short-circuiting:** Use `do` (or `(<$>)`/`(<*>)`) in `evalSafe` so a `Left "division by zero"` inside a subexpression propagates automatically without manual `case` nesting.
- **Mirroring `[a]` in `List a`:** Every list function (`map`, `++`, conversions) maps `[]` $\leftrightarrow$ `Nil` and `(:)` $\leftrightarrow$ `Cons`.
- **Wrapping `newtype` units:** Pattern-match `(C c)` in `toFahrenheit` and wrap the result in `F (...)` so the compiler blocks mixing raw `Double`s with `Celsius`.

---

## 3. Practice Questions

> **Starter File:** [Day06.hs](../practise/Day06.hs) | **Run Tests:** `./tests/run_day.sh 06`

0. **Predict Before Running:** Which declarations fail to compile and why?
   - `type Ring = (Int, Ring)`
   - `newtype Vec2 = Vec2 Double Double`
   - `newtype Id a = Id a`
   <details>
   <summary>Prediction Answers</summary>

   - `type Ring = (Int, Ring)` fails (cycle in type synonym; recursive types require `data` or `newtype`).
   - `newtype Vec2 = Vec2 Double Double` fails (`newtype` must have **exactly 1 constructor and 1 field**; use `data`).
   - `newtype Id a = Id a` compiles cleanly!

   </details>

1. **Natural Numbers (`Nat`):**
   - Define `data Nat = Zero | Succ Nat deriving (Show, Eq)`.
   - Implement `int2nat :: Int -> Nat`, `addNat :: Nat -> Nat -> Nat`, and `multNat :: Nat -> Nat -> Nat` using `addNat`.
2. **Safe Arithmetic with `Maybe` / `Either`:**
   - Define `data Expr = Val Int | Add Expr Expr | Div Expr Expr`.
   - Implement `evalSafe :: Expr -> Either String Int` returning `Left "division by zero"` if any denominator evaluates to `0`.
3. **Custom List Type:**
   - Define `data List a = Nil | Cons a (List a) deriving (Show, Eq)`.
   - Write `toList :: [a] -> List a`, `fromList :: List a -> [a]`, `mapList :: (a -> b) -> List a -> List b`, and `appendList :: List a -> List a -> List a`.
4. **`newtype` Practice:** Define `newtype Celsius = C Double` and `newtype Fahrenheit = F Double`. Write `toFahrenheit :: Celsius -> Fahrenheit` and verify GHC rejects passing a `Double` directly where `Celsius` is expected.
5. **Debug the Broken Code:** Fix the `Either` short-circuiting and negative-`Nat` bugs:
   ```haskell
   int2natBad :: Int -> Nat
   int2natBad 0 = Zero
   int2natBad n = Succ (int2natBad (n - 1))

   evalBad (Div l r) = case evalBad r of
     Right 0 -> Left "division by zero"
     Right b -> (\a -> a `div` b) <$> evalBad l
     Left e  -> Left e
   ```
   <details>
   <summary>Debug Fix</summary>

   - `int2natBad (-1)` diverges; guard `n <= 0 = Zero`.
   - `evalBad` evaluates `r` before `l`—if `l` also errors (e.g., `Div (Div (Val 1) (Val 0)) (Val 0)`), standard left-to-right evaluation should report `l`'s error first (or use `do` binding `a <- evalSafe l` then `b <- evalSafe r`).

   </details>

- **Edge Cases to Test:** Negative `Int` passed to `int2nat`, nested division by zero (`Div (Val 10) (Add (Val 2) (Val (-2)))`), and empty `Nil` list conversions.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> nat2int (multNat (int2nat 3) (int2nat 4))
12
> evalSafe (Div (Val 10) (Add (Val 2) (Val (-2))))
Left "division by zero"
> evalSafe (Div (Val 10) (Val 2))
Right 5
```

</details>

<details>
<summary>Solutions</summary>

1. **Natural Numbers (`Nat`):**
   ```haskell
   data Nat = Zero | Succ Nat deriving (Show, Eq)

   nat2int :: Nat -> Int
   nat2int Zero     = 0
   nat2int (Succ n) = 1 + nat2int n

   int2nat :: Int -> Nat
   int2nat n
     | n <= 0    = Zero
     | otherwise = Succ (int2nat (n - 1))

   addNat :: Nat -> Nat -> Nat
   addNat Zero     n = n
   addNat (Succ m) n = Succ (addNat m n)

   multNat :: Nat -> Nat -> Nat
   multNat Zero     _ = Zero
   multNat (Succ m) n = addNat n (multNat m n)
   ```
2. **Safe Arithmetic with `Either`:**
   ```haskell
   data Expr = Val Int | Add Expr Expr | Div Expr Expr deriving (Show, Eq)

   evalSafe :: Expr -> Either String Int
   evalSafe (Val n)   = Right n
   evalSafe (Add l r) = (+) <$> evalSafe l <*> evalSafe r
   evalSafe (Div l r) = do
     a <- evalSafe l
     b <- evalSafe r
     if b == 0 then Left "division by zero" else Right (a `div` b)
   ```
3. **Custom List Type:**
   ```haskell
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
   ```
4. **`newtype` Practice:**
   ```haskell
   newtype Celsius    = C Double deriving (Show, Eq)
   newtype Fahrenheit = F Double deriving (Show, Eq)

   toFahrenheit :: Celsius -> Fahrenheit
   toFahrenheit (C c) = F (c * 9 / 5 + 32)
   -- Passing 100.0 directly to toFahrenheit fails to typecheck:
   -- Couldn't match expected type 'Celsius' with actual type 'Double'
   ```

**Alternative Solution (`evalSafe` with explicit `case` pattern matching instead of `<$>`/`<*>`/`do`):**
```haskell
evalSafeRec :: Expr -> Either String Int
evalSafeRec (Val n)   = Right n
evalSafeRec (Add l r) = case evalSafeRec l of
  Left err -> Left err
  Right a  -> case evalSafeRec r of
    Left err -> Left err
    Right b  -> Right (a + b)
evalSafeRec (Div l r) = case evalSafeRec l of
  Left err -> Left err
  Right a  -> case evalSafeRec r of
    Left err -> Left err
    Right 0  -> Left "division by zero"
    Right b  -> Right (a `div` b)
```

</details>
