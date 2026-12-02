[Index](../README.md) | [Next: Day 02 →](day-02.md)

# Day 01 — Setup, Haskell Scripts & Basic Types

- **Phase:** 1 — Core Foundations & Fluency
- **Syllabus:** Week 1 (Lectures 1–3, Lab 1–2)
- **Topics:** Introduction to Functional Programming, Getting Started with Haskell, Haskell Script, Basic Types
- **Target Time:** 1.5 hours

---

## 1. Reading Material

- **Course Notes:** Week 1 Lectures 1–3 & Lab 1–2 (*Install Haskell*, *Getting Started with Haskell*).
- **Supplementary Reading (Optional):**
  - *Programming in Haskell* (Graham Hutton, 2nd ed.): Ch. 1 (Introduction), Ch. 2 (First Steps), Ch. 3 (Types and Classes, §§3.1–3.4).
  - *Learn You a Haskell for Great Good!* (LYAH): Ch. 1 (*Ready, Set, Go!*) & Ch. 2 (*Types and Typeclasses*).

---

## 2. How It Works

### Functional Programming Mental Model
In Haskell, programs are **expressions evaluated to values**, not sequences of mutable state updates:
- **Immutability:** Variables bind to values once (`x = 5` is a mathematical definition, not assignment).
- **Referential Transparency:** Calling `f 3` always yields the same result and has no hidden side effects.
- **Static & Strong Typing:** Every expression has a type checked at compile time; Haskell uses Hindley–Milner type inference, so GHC can infer types even when you omit signatures (though writing explicit signatures is best practice).

### Haskell Scripts & Layout Rules
A `.hs` file is a script containing definitions.
- Indentation matters (**off-side rule**): definitions in the same block (`where`, `let`, `do`, top-level) must align vertically.
- Never mix tabs and spaces—configure your editor to insert spaces.
- Comments: `-- single line` and `{- multi-line -}`.

```haskell
-- Day01.hs
module Day01 where

double :: Int -> Int
double x = x + x

quadruple :: Int -> Int
quadruple x = double (double x)

-- Curried multi-argument function
addThree :: Int -> Int -> Int -> Int
addThree x y z = x + y + z
```

### Basic Types
- `Bool`: `True`, `False` (`&&`, `||`, `not`)
- `Char`: `'a'`, `'Z'`
- `String`: type synonym for `[Char]`
- `Int` (fixed-width machine integer, fast) vs `Integer` (arbitrary-precision, never overflows)
- `Float` / `Double`: floating-point numbers (`/` requires `Fractional`, while integer division uses `div` and `mod`)
- **Lists `[a]`:** Homogeneous, variable-length (`[1, 2, 3]`, `1 : 2 : 3 : []`)
- **Tuples `(a, b)`:** Heterogeneous, fixed-length (`('A', 42, True)`)

### Common Pitfalls
- **Division error:** `5 / 2` works as `Double`/`Fractional`, whereas `length xs / 2` fails because `length` returns `Int`. Use `div (length xs) 2` or `fromIntegral (length xs) / 2`.
- **Negative numbers:** Pass negative literals in parentheses: `double (-3)`, not `double -3` (parsed as `double - 3`).

### Key Tricks for Today's Practice
- **Bridging `Int` to `Double`:** `sum` and `length` on `[Int]` both yield `Int`, while `(/)` needs a `Fractional` type like `Double`. Wrap *both* sides with `fromIntegral` before dividing.
- **Safe `init` without crashing on `[]`:** `take (length xs - 1) xs` works even when `xs` is empty (`take (-1) [] == []`), whereas `Prelude.init []` throws an exception.
- **Trimming both ends (`middleThree`):** Guard `length xs < 2` first, then combine `drop 1` (removes the first element) with `take (length xs - 1)` (removes the last element).
- **Parenthesize negative arguments:** Always write `double (-5)`, never `double -5`.

---

## 3. Practice Questions

> **Starter File:** [Day01.hs](../practise/Day01.hs) | **Run Tests:** `./tests/run_day.sh 01`

0. **Predict Before Running:** Without opening GHCi, predict the result/error of:
   - `take (-1) [1, 2, 3]`
   - `div 7 2` vs `7 / 2`
   - `double -3` vs `double (-3)`
   <details>
   <summary>Prediction Answers</summary>

   - `take (-1) [1, 2, 3]` $\rightarrow$ `[]` (`take` clamps negative counts to `0`).
   - `div 7 2` $\rightarrow$ `3` (`Integral`), while `7 / 2` $\rightarrow$ `3.5` (`Fractional`).
   - `double -3` $\rightarrow$ parse/type error (parsed as `double - 3`); `double (-3)` $\rightarrow$ `-6`.

   </details>

1. **GHCi Fluency:** Start `ghci`, enable warnings with `:set -Wall`, and inspect the types of `head`, `tail`, `take`, `(++)`, `div`, `(/)`, and `not` using `:t`.
2. **Script Basics:** Create `Day01.hs` and implement without type errors:
   - `average :: [Int] -> Double` (hint: use `fromIntegral`).
   - `lastElem :: [a] -> a` using `head` and `reverse` (or `length` and `(!!)`).
   - `initList :: [a] -> [a]` (all elements except the last) using `take` and `length`.
3. **Tuple & List Practice:** Write `swapPair :: (a, b) -> (b, a)` and `middleThree :: [a] -> [a]` that drops the first and last element of a list of length $\ge 2$ (decide what it returns for shorter lists).
4. **Debug the Error:** Load the broken snippet below into GHCi and fix all type/syntax issues:
   ```haskell
   badDiv xs = sum xs / length xs
   negCheck = double -5
   ```
- **Edge Cases to Test:** Singleton lists (`[42]`) for `lastElem`, `initList`, and `average`; empty `[]` and length-1/length-2 lists for `middleThree`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> average [1, 2, 3, 4]
2.5
> lastElem [10, 20, 30]
30
> initList [10, 20, 30]
[10,20]
> swapPair ('x', 99)
(99,'x')
```

</details>

<details>
<summary>Solutions</summary>

1. **GHCi `:t` output (GHC 9.6):**
   ```text
   head :: GHC.Stack.Types.HasCallStack => [a] -> a
   tail :: GHC.Stack.Types.HasCallStack => [a] -> [a]
   take :: Int -> [a] -> [a]
   (++) :: [a] -> [a] -> [a]
   div  :: Integral a => a -> a -> a
   (/)  :: Fractional a => a -> a -> a
   not  :: Bool -> Bool
   ```
2. **Script Basics:**
   ```haskell
   average :: [Int] -> Double
   average [] = error "average: empty list"
   average xs = fromIntegral (sum xs) / fromIntegral (length xs)

   lastElem :: [a] -> a
   lastElem [] = error "lastElem: empty list"
   lastElem xs = head (reverse xs)

   initList :: [a] -> [a]
   initList xs = take (length xs - 1) xs
   ```
3. **Tuple & List Practice:**
   ```haskell
   swapPair :: (a, b) -> (b, a)
   swapPair (x, y) = (y, x)

   -- Returns [] when length < 2
   middleThree :: [a] -> [a]
   middleThree xs
     | length xs < 2 = []
     | otherwise     = drop 1 (take (length xs - 1) xs)
   ```
4. **Debug the Error:**
   ```haskell
   badDiv :: [Int] -> Double
   badDiv xs = fromIntegral (sum xs) / fromIntegral (length xs)

   negCheck :: Int
   negCheck = double (-5)
   ```

**Alternative Solutions (Direct Recursion, without `sum`/`length`/`take`/`drop`/`reverse`/`head`):**
```haskell
{-# LANGUAGE BangPatterns #-}

averageRec :: [Int] -> Double
averageRec [] = error "averageRec: empty list"
averageRec xs = go 0 (0 :: Int) xs
  where
    go !s !n []     = fromIntegral s / fromIntegral n
    go !s !n (y:ys) = go (s + y) (n + 1) ys

lastElemRec :: [a] -> a
lastElemRec []     = error "lastElemRec: empty list"
lastElemRec [x]    = x
lastElemRec (_:xs) = lastElemRec xs

initListRec :: [a] -> [a]
initListRec []     = []
initListRec [_]    = []
initListRec (x:xs) = x : initListRec xs

middleThreeRec :: [a] -> [a]
middleThreeRec []     = []
middleThreeRec [_]    = []
middleThreeRec (_:xs) = initListRec xs
```

</details>
