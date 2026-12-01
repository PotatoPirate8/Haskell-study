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

---

## 3. Practice Questions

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
