[← Previous: Day 01](day-01.md) | [Index](../README.md) | [Next: Day 03 →](day-03.md)

# Day 02 — Operators, Polymorphism, Pattern Matching & Functions

- **Phase:** 1 — Core Foundations & Fluency
- **Syllabus:** Week 2 (Lectures 4–6, Lab 3–4)
- **Topics:** Types of Operators, Polymorphism and Classes, Defining Functions, Pattern Matching, Functions as Values
- **Target Time:** 1.5–2 hours

---

## 1. Reading Material

- **Course Notes:** Week 2 Lectures 4–6 & Lab 3–4 (*Defining Functions*).
- **Supplementary Reading (Optional):**
  - *Programming in Haskell* (Hutton): Ch. 3 (Types and Classes, §§3.5–3.9) & Ch. 4 (Defining Functions).
  - *Learn You a Haskell*: Ch. 3 (*Syntax in Functions*).

---

## 2. How It Works

### Operators, Sections & Fixity
Any two-argument function can be used infix with backticks (``5 `mod` 2``), and any infix operator can be used prefix in parentheses (`(+) 3 4`).
- **Operator sections** partially apply an operator:
  - `(+ 1)` is `\x -> x + 1`
  - `(1 /)` is `\x -> 1 / x`
  - `(/ 2)` is `\x -> x / 2` (note argument order!)

### Parametric Polymorphism vs. Typeclasses (Ad-hoc Polymorphism)
- **Parametric polymorphism:** Works uniformly for *any* type `a`:
  ```haskell
  id :: a -> a
  fst :: (a, b) -> a
  ```
- **Typeclass constraints (ad-hoc polymorphism):** Works for any type `a` that implements a specific interface (`Eq`, `Ord`, `Num`, `Show`, `Read`):
  ```haskell
  elem :: Eq a => a -> [a] -> Bool
  sort :: Ord a => [a] -> [a]
  ```
  Notice that `Eq a =>` appears before the function arrows.

### Defining Functions & Pattern Matching
Haskell tries equations **top to bottom** and stops at the first match:
```haskell
-- Pattern matching on constructors
describeList :: [a] -> String
describeList []     = "empty"
describeList [_]    = "singleton"
describeList (x:xs) = "multiple"

-- As-patterns (@) keep both the whole value and its parts
duplicateHead :: [a] -> [a]
duplicateHead []       = []
duplicateHead xs@(x:_) = x : xs

-- Guards (boolean conditions)
grade :: Int -> Char
grade score
  | score >= 70 = 'A'
  | score >= 60 = 'B'
  | score >= 50 = 'C'
  | otherwise   = 'F'
```

### Functions as Values (Lambdas & Currying)
Functions are first-class values: they can be stored in tuples/lists, passed as arguments, and returned.
- Every multi-argument function in Haskell is **curried**: `add :: Int -> (Int -> Int)`.
- Lambda expressions: `\x y -> x * x + y * y`.

### Common Pitfalls
- **Non-exhaustive patterns:** Forgetting `[]` or a fallback case causes a runtime crash (`Non-exhaustive patterns`). Always run with `:set -Wall` so GHC warns you.
- **Repeated pattern variables:** Writing `same x x = True` is **illegal** in Haskell (variables in a pattern must be linear/distinct). Write `same x y = x == y` with `Eq a =>`.

---

## 3. Practice Questions

1. **Sections & Types:** Predict the types of `(1:)`, `(:[])`, `(++ "!")`, and `map (+2)`, then verify each with `:t` in GHCi.
2. **Pattern Matching & Guards:**
   - Write `safetail :: [a] -> [a]` in **three** ways: (a) conditional expression (`if null xs`), (b) guarded equations, (c) pattern matching.
   - Write `halve :: [a] -> ([a], [a])` splitting an even-length list in half.
   - Write `third :: [a] -> a` using: (a) `head` and `tail`, (b) list indexing `(!!)`, (c) pattern matching `(x:y:z:_)`.
3. **Currying & Lambdas:** Rewrite `mult :: Int -> Int -> Int -> Int` (`mult x y z = x * y * z`) using nested lambda expressions `\x -> ...`.
4. **Functions as Values:** Write `applyTwice :: (a -> a) -> a -> a` and `compose :: (b -> c) -> (a -> b) -> a -> c` without using `(.)`. Test `applyTwice (+3) 10` and `applyTwice reverse [1,2,3]`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> safetail ([] :: [Int])
[]
> safetail [1,2,3]
[2,3]
> halve [1,2,3,4,5,6]
([1,2,3],[4,5,6])
> applyTwice (*2) 5
20
```

</details>
