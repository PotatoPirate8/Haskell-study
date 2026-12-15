[Index](../README.md) | [Day 02 →](day-02.md)

# Day 01 — Setup, Haskell Scripts & Basic Types

- **Phase:** 1 — Core Foundations, Recursion, Pattern Matching & Typeclasses
- **Syllabus:** Week 1 (`Course_Details.pptx`, `Installing Haskell.pdf`, Lectures 1–3, Lab 1 + Solution, Practice Sheets 1–2)
- **Slides & PDFs:** [Course_Details.pptx](../slides/Week%201%20Lectures/Course_Details.pptx), [Installing Haskell.pdf](../slides/Week%201%20Lectures/Installing%20Haskell.pdf), [Haskell_Lecture_1.pdf](../slides/Week%201%20Lectures/Haskell_Lecture_1.pdf), [Haskell_Lecture_2.pdf](../slides/Week%201%20Lectures/Haskell_Lecture_2.pdf), [Haskell_Lecture_3.pdf](../slides/Week%201%20Lectures/Haskell_Lecture_3.pdf), [Week_1_Lab_1.pdf](../slides/Week%201%20Lectures/Week_1_Lab_1.pdf), [Week_1_Lab_1_Solution.pdf](../slides/Week%201%20Lectures/Week_1_Lab_1_Solution.pdf), [Basic_Practice_Exercise_Sheet_1.pdf](../slides/Week%201%20Lectures/Basic_Practice_Exercise_Sheet_1.pdf), [Basic_Practice_Exercise_Sheet_2.pdf](../slides/Week%201%20Lectures/Basic_Practice_Exercise_Sheet_2.pdf)
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) (§§1, 2.1, 3, 4.1)
- **Target Time:** 1.5–2 hours

---

## 1. Reading Material

- **Course Slides & Labs:**
  - [Course_Details.pptx](../slides/Week%201%20Lectures/Course_Details.pptx) — COMP2312 roadmap and assessment model.
  - [Installing Haskell.pdf](../slides/Week%201%20Lectures/Installing%20Haskell.pdf) — GHC 9.6 / GHCup toolchain, `ghci`, `cabal repl --build-depends filepath`.
  - [Haskell_Lecture_1.pdf](../slides/Week%201%20Lectures/Haskell_Lecture_1.pdf) — Expressions, arithmetic, booleans, infix/prefix functions, application precedence.
  - [Haskell_Lecture_2.pdf](../slides/Week%201%20Lectures/Haskell_Lecture_2.pdf) — Pure functions, referential transparency, reduction traces, basic types, naming rules.
  - [Haskell_Lecture_3.pdf](../slides/Week%201%20Lectures/Haskell_Lecture_3.pdf) — Editors/HLS, GHCi commands, `.hs` scripts, `++`, `mod`, simple guards.
  - [Week_1_Lab_1.pdf](../slides/Week%201%20Lectures/Week_1_Lab_1.pdf) & [Week_1_Lab_1_Solution.pdf](../slides/Week%201%20Lectures/Week_1_Lab_1_Solution.pdf) — Precedence, homogeneous lists vs tuples, passing operators, `(.)`, equality chaining.
  - [Basic_Practice_Exercise_Sheet_1.pdf](../slides/Week%201%20Lectures/Basic_Practice_Exercise_Sheet_1.pdf) & [Basic_Practice_Exercise_Sheet_2.pdf](../slides/Week%201%20Lectures/Basic_Practice_Exercise_Sheet_2.pdf) — Numeric, list, and `if/then/else` drills.
- **Supplementary Reading (Optional):**
  - *Programming in Haskell* (Hutton, 2nd ed.): Ch. 1–2, Ch. 3 (§§3.1–3.4).
  - *Learn You a Haskell for Great Good!* (LYAH): Ch. 1 (*Ready, Set, Go!*) & Ch. 2 (*Types and Typeclasses*).

---

## 2. How It Works

### Pure Functional Programming & Referential Transparency
In Haskell, programs are **expressions evaluated to values**, not sequences of mutable state changes:
- **Pure Functions:** A function is deterministic (same input always returns the same output) and has **no side effects** (no mutating globals/arguments, no hidden console/file/network I/O).
- **Referential Transparency:** Any expression `f x` can be replaced by its resulting value without changing program behaviour, enabling equational substitution traces:
  ```text
  3 + addDouble 4 5
    -> 3 + 2 * (4 + 5)
    -> 3 + 2 * 9
    -> 3 + 18
    -> 21
  ```
- **Static & Strong Typing:** Type mismatches (`25 + "Apples"`, `25 == True`) are caught at compile time.

### GHC 9.6, GHCi & Cabal Toolchain
- **Launch REPL:** `ghci` (or `cabal repl --build-depends filepath` when loading an external package like `System.FilePath`).
- **Essential GHCi Commands:**
  - `:l File.hs` / `:load File.hs` — load a script
  - `:r` / `:reload` — reload the current script after editing
  - `:t expr` — inspect the inferred type of `expr`
  - `:i Name` — inspect a type, typeclass, instances, and operator fixity
  - `:set prompt "ghci>"` — customize prompt *(Note: Lecture 3 slide text prints `:set prompt "editor name"`, whereas in GHCi `:set prompt` sets the prompt string and `:set editor` sets the external editor for `:edit`)*
  - `:set -Wall` — turn on all compiler warnings (always enable this while studying and in the exam!)
  - `:?` (help), `:quit` or `Ctrl + D` (exit), `Ctrl + L` (clear screen)

### Haskell Script Structure, Capitalization & Layout
```haskell
module Day01 where

-- Single-line comment
{- Multi-line comment -}

double :: Int -> Int
double x = x + x

-- Definitions are order-independent inside a .hs module
quadruple :: Int -> Int
quadruple x = double (double x)

addThree :: Int -> Int -> Int -> Int
addThree x y z = x + y + z
```
- **Capitalization rule:**
  - **Lowercase** first letter: value/function names and type variables (`double`, `x`, `a`).
  - **Uppercase** first letter: concrete types, type constructors, typeclasses, and data constructors (`Int`, `Bool`, `True`, `False`).
- **Off-side (layout) rule:** Indentation defines blocks (`where`, `let`, `do`, top-level). Always use **spaces**, never mix tabs and spaces.

### Basic Types
- `Int`: fixed-width machine integer (fast, bounded).
- `Integer`: arbitrary-precision integer (never overflows, e.g., `12345678901234567890`).
- `Float` / `Double`: single vs double-precision floating-point numbers (`/` requires `Fractional`; integer division uses `div` and `mod`).
- `Bool`: `True`, `False` (`&&`, `||`, `not`, `==`, `/=`).
- `Char` (`'a'`) and `String` (synonym for `[Char]`, e.g., `"Haskell"`).
- **Lists `[a]`:** Homogeneous, variable-length (`[1, 2, 3]`).
- **Tuples `(a, b)`:** Heterogeneous, fixed-length (`('A', 42, True)`).

### Precedence, Infix/Prefix, Negatives & Operators
From highest to lowest (relevant today):
1. **Function application** `f x` (precedence 10, left-associative) — binds **tighter than every operator**:
   - `succ 23 * 15` parses as `(succ 23) * 15` = `360`, **not** `succ (23 * 15)` = `346`.
2. **Function composition `(.)`** (precedence 9, right-associative): `(f . g) x = f (g x)`.
3. **Exponentiation `(^)`** (precedence 8, right-associative): `2 + 3 * 4 ^ 5` = `2 + (3 * (4 ^ 5))`.
4. **Multiplication / division `(*)`, `(/)`** (precedence 7, left-associative).
5. **Addition / subtraction `(+)`, `(-)`** (precedence 6, left-associative).
6. **Equality / comparison `(==)`, `(/=)`, `(<)`, `(<=)`, `(>)`, `(>=)`** (precedence 4, **non-associative**).
7. **Logical AND `(&&)`** (precedence 3, right-assoc) and **OR `(||)`** (precedence 2, right-assoc).
8. **Low-precedence application `($)`** (precedence 0, right-assoc): `double $ double 4` $\equiv$ `double (double 4)`.

- **Infix $\leftrightarrow$ Prefix:**
  - Prefix 2-arg function $\to$ infix via backticks: ``23 `div` 15``, ``23 `mod` 15``.
  - Infix operator $\to$ prefix via parentheses: `(+)`, `(*)`, `(==)`. Operators can be passed as function values: `magicFun op a b = op a b`, called as `magicFun (*) 5 8`.
- **Negative literals:** Always parenthesize negative numbers in expressions: `double (-3)` or `2 * (-45)`. Without parens, `double -3` parses as subtraction `(double) - 3`!
- **Equality chaining pitfall:** `(==)` is **non-associative**, so `x == y == z` is a syntax/type error. Write `(x == y) && (y == z)`.

### Key Tricks for Today's Practice
- **Bridging `Int` to `Double`:** `sum` and `length` on `[Int]` both return `Int`, while `(/)` requires a `Fractional` type (`Double`). Wrap *both* sides with `fromIntegral` before dividing: `fromIntegral (sum xs) / fromIntegral (length xs)`.
- **Safe `init` without crashing on `[]`:** `take (length xs - 1) xs` returns `[]` even on `[]` (because `take (-1) [] == []`), whereas `Prelude.init []` crashes.
- **Trimming both ends (`middleThree`):** Check `length xs < 2` first with a guard, then combine `drop 1` and `take (length xs - 1)`.
- **Homogeneity check:** A list of tuples like `[(1, 2), (3, 4, 5)]` fails to compile because a 2-tuple and a 3-tuple have different types! Similarly, `2 : 3 : [] : 4 : 5 : []` fails because `[]` has type `[a]`, not a number, whereas `[] : [] :: [[a]]` is valid.

---

## 3. Practice Questions

> **Starter File:** [Day01.hs](../practise/Day01.hs) | **Run Tests:** `./tests/run_day.sh 01`

0. **Predict Before Running:** Without opening GHCi, predict the value, type, or error of each expression:
   - `take (-1) [1, 2, 3]`
   - `succ 23 * 15`
   - `2 + 3 * 4 ^ 5`
   - `div 7 2` vs `7 / 2`
   - `double -3` vs `double (-3)`
   - `2 : 3 : [] : 4 : 5 : []` vs `[] : []`
   - `1 == 1 == True` vs `(1 == 1) && (2 == 2)`
   <details>
   <summary>Prediction Answers</summary>

   - `take (-1) [1, 2, 3]` $\rightarrow$ `[]` (`take` treats counts $\le 0$ as `0`).
   - `succ 23 * 15` $\rightarrow$ `360` (application binds tighter than `*`: `(succ 23) * 15`).
   - `2 + 3 * 4 ^ 5` $\rightarrow$ `3074` (`2 + (3 * (4 ^ 5))` = `2 + 3 * 1024`).
   - `div 7 2` $\rightarrow$ `3` (`Integral`), while `7 / 2` $\rightarrow$ `3.5` (`Fractional`).
   - `double -3` $\rightarrow$ type error (parsed as `double - 3`); `double (-3)` $\rightarrow$ `-6`.
   - `2 : 3 : [] : 4 : 5 : []` $\rightarrow$ type error (`[]` is a list, cannot mix with numeric elements); `[] : []` $\rightarrow$ `[[]]` of type `[[a]]`.
   - `1 == 1 == True` $\rightarrow$ parse error (`==` is non-associative, cannot be chained); `(1 == 1) && (2 == 2)` $\rightarrow$ `True`.

   </details>

1. **GHCi Fluency:** Start `ghci`, run `:set -Wall`, and inspect the types and fixities of `head`, `tail`, `take`, `(++)`, `div`, `(/)`, `(==)`, `(.)`, and `($)` using `:t` and `:i`.
2. **Script Basics ([Day01.hs](../practise/Day01.hs)):** Implement without type errors or warnings:
   - `average :: [Int] -> Double` (hint: `fromIntegral`).
   - `lastElem :: [a] -> a` using `head` and `reverse` (guarding `[]` with `error`).
   - `initList :: [a] -> [a]` returning all elements except the last (and `[]` on `[]`).
3. **Tuples, Lists & Lab 1 Warmup:**
   - Implement `swapPair :: (a, b) -> (b, a)` and `middleThree :: [a] -> [a]` (drops first and last element when `length xs >= 2`, else `[]`).
   - In GHCi, define `threeEqual x y z = (x == y) && (y == z)` and `magicFun op a b = op a b`; test `magicFun (*) 5 8` and `double . double $ 4`.
4. **Debug the Broken Code:** Fix all type/syntax/precedence errors in [Day01.hs](../practise/Day01.hs) (`badDiv`, `negCheck`) and in the snippet below:
   ```haskell
   badDiv xs = sum xs / length xs
   negCheck = double -5
   chainEq x y z = x == y == z
   ```
- **Edge Cases to Test:** Singleton lists (`[7]`, `[42]`) for `average`, `lastElem`, and `initList`; empty `[]` for `initList` and `middleThree`; length-2 list `[1, 2]` for `middleThree`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> average [1, 2, 3, 4]
2.5
> lastElem [10, 20, 30]
30
> initList [10, 20, 30]
[10,20]
> initList ([] :: [Int])
[]
> swapPair ('x', 99)
(99,'x')
> middleThree [1, 2, 3, 4]
[2,3]
> middleThree [1, 2]
[]
> negCheck
-10
```

Run automated tests:
```bash
./tests/run_day.sh 01
# Day01: ALL 13 PASSED
```

</details>

<details>
<summary>Solutions</summary>

1. **GHCi `:t` / `:i` output (GHC 9.6):**
   ```text
   head :: GHC.Stack.Types.HasCallStack => [a] -> a
   tail :: GHC.Stack.Types.HasCallStack => [a] -> [a]
   take :: Int -> [a] -> [a]
   (++) :: [a] -> [a] -> [a]      -- infixr 5
   div  :: Integral a => a -> a -> a -- infixl 7
   (/)  :: Fractional a => a -> a -> a -- infixl 7
   (==) :: Eq a => a -> a -> Bool -- infix 4 (non-associative)
   (.)  :: (b -> c) -> (a -> b) -> a -> c -- infixr 9
   ($)  :: (a -> b) -> a -> b     -- infixr 0
   ```
2. **Script Basics (`Day01.hs`):**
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
3. **Tuples, Lists & Lab 1 Warmup:**
   ```haskell
   swapPair :: (a, b) -> (b, a)
   swapPair (x, y) = (y, x)

   middleThree :: [a] -> [a]
   middleThree xs
     | length xs < 2 = []
     | otherwise     = drop 1 (take (length xs - 1) xs)

   threeEqual :: Eq a => a -> a -> a -> Bool
   threeEqual x y z = (x == y) && (y == z)

   magicFun :: (Int -> Int -> Int) -> Int -> Int -> Int
   magicFun op a b = op a b
   ```
4. **Debug the Broken Code:**
   ```haskell
   badDiv :: [Int] -> Double
   badDiv [] = error "badDiv: empty list"
   badDiv xs = fromIntegral (sum xs) / fromIntegral (length xs)

   negCheck :: Int
   negCheck = double (-5)

   chainEq :: Eq a => a -> a -> a -> Bool
   chainEq x y z = (x == y) && (y == z)
   ```

</details>
