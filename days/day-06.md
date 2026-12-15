[← Day 05](day-05.md) | [Index](../README.md) | [Day 07 →](day-07.md)

# Day 06 — Standard Typeclasses & Pattern Matching

- **Phase:** 1 — Core Foundations, Recursion, Pattern Matching & Typeclasses
- **Syllabus:** Week 4 (Lectures 11–12, Lab 4)
- **Slides & PDFs:** [Haskell_Lecture_11.pdf](../slides/Week%204%20Lectures/Haskell_Lecture_11.pdf), [Haskell_Lecture_12.pdf](../slides/Week%204%20Lectures/Haskell_Lecture_12.pdf), [Week_4_Lab_4.pdf](../slides/Week%204%20Lectures/Week_4_Lab_4.pdf)
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) (§§2.3, 5.1)
- **Target Time:** 1.5–2 hours

---

## 1. Reading Material

- **Course Slides & Labs:**
  - [Haskell_Lecture_11.pdf](../slides/Week%204%20Lectures/Haskell_Lecture_11.pdf) — Typeclasses (`=>`), `Eq`, `Ord` (`Ordering`, `compare`), `Show`, `Read` ambiguity, `Enum`, `Bounded`, `Num`, `Integral`, `Floating`, type operators vs data constructors `(,)`.
  - [Haskell_Lecture_12.pdf](../slides/Week%204%20Lectures/Haskell_Lecture_12.pdf) — Top-down pattern matching, literals, wildcards, tuples, `(x:xs)` precedence rule, strings `(_:'a':_)`, nested patterns, comprehensions, as-patterns `@`, patterns vs guards, non-exhaustive pattern crashes.
  - [Week_4_Lab_4.pdf](../slides/Week%204%20Lectures/Week_4_Lab_4.pdf) — Reinforcing pattern matching in recursive definitions.
- **Supplementary Reading (Optional):**
  - *Programming in Haskell* (Hutton, 2nd ed.): Ch. 3 (§§3.8–3.9) & Ch. 4 (§4.4 Pattern matching).
  - *Learn You a Haskell for Great Good!* (LYAH): Ch. 2 (*Typeclasses 101*) & Ch. 3 (*Pattern matching*).

---

## 2. How It Works

### Standard Typeclasses & Static Class Constraints
A **typeclass** is an interface specifying operations a type supports; GHC checks all class constraints **statically at compile time** using `=>`:
```haskell
(==) :: Eq a => a -> a -> Bool
```

1. **`Eq`:** Equality (`==`, `/=`). Supported by all basic types & containers **except functions**.
2. **`Ord` (`Eq a => Ord a`):** Total ordering (`<`, `<=`, `>`, `>=`, `min`, `max`, `compare :: a -> a -> Ordering`).
   - `Ordering` has values `LT | EQ | GT`.
   - Built-in rules: `False < True`; `Nothing < Just x`; lists & tuples compare lexicographically. Functions are *not* in `Ord`.
3. **`Show`:** `show :: Show a => a -> String` (not functions).
4. **`Read`:** `read :: Read a => String -> a`.
   - **Ambiguity Pitfall:** Writing `read "4"` by itself fails with `Ambiguous type variable 'a' arising from a use of 'read'` because GHC doesn't know what type to parse into.
   - **Two Fixes:** Provide a typed context (`read "5" - 2`) OR an explicit type annotation (`read "4" :: Int`, `read "[1,2,3]" :: [Int]`, `read "(3,'a')" :: (Int, Char)`).
5. **`Enum`:** Sequential types usable in `[a..b]` ranges (`succ`, `pred`): `()`, `Bool`, `Char`, `Ordering`, `Int`, `Integer`, `Float`, `Double`.
6. **`Bounded`:** Polymorphic constants `minBound` and `maxBound` (e.g., `maxBound :: Bool == True`, `maxBound :: (Bool, Int, Char)`).
7. **`Num`, `Integral`, `Floating`:**
   - `Num` (`+`, `-`, `*`, `negate`, `abs`): numeric literals are polymorphic (`20 :: Num t => t`).
   - **Type-Mixing Pitfall:** `(5 :: Int) * (6 :: Integer)` fails because `(*)` has type `Num a => a -> a -> a` (both arguments must have the **same** type). By contrast, `5 * (6 :: Integer)` works because `5` unifies with `Integer`.
   - `Integral`: whole numbers only (`div`, `mod`, `Int`, `Integer`); `Floating`: `sqrt`, `pi`, `Float`, `Double`.
- **Type Operators vs Data Constructors:** `(,)` works at the *type level* to build `(Bool, Char)` and at the *value level* (`(,) True 'a' == (True, 'a')`) to build pairs.

### Pattern Matching Rules & Idioms
Patterns are checked **top-down**, binding structure components on the first match:
- **Literals, Variables, Wildcard `_`:**
  ```haskell
  nonZero :: Int -> Bool
  nonZero 0 = False
  nonZero _ = True
  ```
- **Tuples:** `addVectors (x1, y1) (x2, y2) = (x1 + x2, y1 + y2)` (much cleaner than `fst`/`snd`).
- **Lists & Strings (`[Char]`):** `[]`, `[x]`, `(x:[])`, `(x:xs)`, `(x:y:ys)`, `(_:'a':_)` (matches strings whose 2nd character is `'a'`).
  - **Parenthesis Rule:** Always write `head' (x:_) = x`, **never** `head' x:_ = x`! Function application binds tighter than `(:)`, so `head' x:_` is a parse error.
- **Nested Patterns:** `thirdOfSecond (_:(_:_:x:_):_) = x` extracts the 3rd element of the 2nd sublist in one pattern!
- **In List Comprehensions:** `[a + b | (a, b) <- xs]`.
- **As-Patterns (`@`):** `name@pattern` keeps a handle on the whole matched value while destructuring it:
  ```haskell
  capital :: String -> String
  capital ""          = "Empty string!"
  capital whole@(x:_) = "The first letter of " ++ whole ++ " is " ++ [x]
  ```
- **Patterns vs Guards:** Use **pattern matching** when branching on constructor/value shape (`[]` vs `(x:xs)`, `0` vs `_`); use **guards** when branching on Boolean comparisons (`x <= y`, `null xs`).
- **Non-Exhaustive Patterns Pitfall:** Omitting a case compiles silently (unless `-Wall` is on!) and crashes at runtime with `*** Exception: Non-exhaustive patterns in function ...`. Always enable `:set -Wall`.

### Key Tricks for Today's Practice
- **Three faces of `safetail` (`Day02.hs`):** Implement `safetailCond` (`if/then/else` + `null`), `safetailGuard` (`|` + `null`), and `safetailPat` (`[]` / `(_:xs)`), then compare how clean pattern matching is!
- **`thirdPat` with `_`:** `thirdPat (_:_:x:_) = x` matches any list of length $\ge 3$ directly; add a catch-all `thirdPat _ = error ...` so `-Wall` reports zero incomplete-pattern warnings.
- **Read & Bounded in GHCi:** Always annotate standalone `read`, `minBound`, and `maxBound` expressions (`minBound :: (Bool, Char)`).

---

## 3. Practice Questions

> **Starter File:** [Day02.hs](../practise/Day02.hs) | **Run Tests:** `./tests/run_day.sh 02` + self-contained Typeclasses & As-pattern GHCi drills.

0. **Predict Before Running:** Without GHCi, predict the result or compiler/runtime error of:
   - `Nothing < Just (-999)`
   - `read "42"` vs `read "42" + 1` vs `(read "42" :: Int)`
   - `(5 :: Int) * (6 :: Integer)` vs `5 * (6 :: Integer)`
   - `minBound :: (Bool, Char)`
   - `(\xs -> case xs of (_:(_:x:_):_) -> x) [[1,2], [10,20,30]]`
   <details>
   <summary>Prediction Answers</summary>

   - `Nothing < Just (-999)` $\rightarrow$ `True` (`Nothing` is always less than any `Just`).
   - `read "42"` $\rightarrow$ compile error (`Ambiguous type variable`); `read "42" + 1` $\rightarrow$ `43` (`Num a`); `read "42" :: Int` $\rightarrow$ `42`.
   - `(5 :: Int) * (6 :: Integer)` $\rightarrow$ compile error (cannot mix `Int` and `Integer`); `5 * (6 :: Integer)` $\rightarrow$ `30`.
   - `minBound :: (Bool, Char)` $\rightarrow$ `(False,'\NUL')`.
   - `30` (1st sublist `[1,2]` skipped, then 3rd element `x = 30` of `[10,20,30]`).

   </details>

1. **Completing [Day02.hs](../practise/Day02.hs):** Implement all remaining functions and run `./tests/run_day.sh 02`:
   - `safetailCond`, `safetailGuard`, `safetailPat :: [a] -> [a]`
   - `halve :: [a] -> ([a], [a])`
   - `thirdHT`, `thirdIdx`, `thirdPat :: [a] -> a`
   - `mult :: Int -> Int -> Int -> Int`
   - `applyTwice :: (a -> a) -> a -> a` and `compose :: (b -> c) -> (a -> b) -> a -> c`
2. **Typeclass & `Ordering` Drills (GHCi):**
   - Check `compare [1, 2] [1, 2, 0]`, `(,) True 'z'`, `succ LT`, and `maxBound :: (Bool, Int, Char)`.
   - Parse `"[10, 20, 30]"` as `[Int]` and `"(True, 'a')"` as `(Bool, Char)` using `read`.
3. **As-Patterns & Nested Patterns (Scratch File):**
   - Write `capital :: String -> String` using an as-pattern `whole@(x:_)`.
   - Write `hasSecondA :: String -> Bool` using string pattern `(_:'a':_)` (remember the catch-all `_ = False`!).
   - Write `thirdOfSecond :: [[a]] -> a` using a nested cons pattern `(_:(_:_:x:_):_)`.
4. **Debug the Broken Code:** Load with `:set -Wall` and fix every compiler/runtime error:
   ```haskell
   headBroken x:_ = x
   badRead = read "123"
   badMix = (5 :: Int) + (6 :: Integer)
   partialSecond [_, x] = x
   ```
- **Edge Cases to Test:** `safetailCond []`, `safetailGuard []`, `safetailPat []`, `halve []`, `halve [1]`, `hasSecondA ""`, `hasSecondA "a"`, `hasSecondA "ba"`, `capital ""`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> safetailPat ([] :: [Int])
[]
> thirdPat [10, 20, 30, 40]
30
> capital "Haskell"
"The first letter of Haskell is H"
> hasSecondA "cat"
True
> hasSecondA "a"
False
> thirdOfSecond [[1], [10, 20, 30, 40]]
30
```

Run automated tests:
```bash
./tests/run_day.sh 02
# Day02: ALL 15 PASSED
```

</details>

<details>
<summary>Solutions</summary>

```haskell
-- Day02.hs
module Day02 where

safetailCond :: [a] -> [a]
safetailCond xs = if null xs then [] else tail xs

safetailGuard :: [a] -> [a]
safetailGuard xs
  | null xs   = []
  | otherwise = tail xs

safetailPat :: [a] -> [a]
safetailPat []     = []
safetailPat (_:xs) = xs

halve :: [a] -> ([a], [a])
halve xs = splitAt (length xs `div` 2) xs

thirdHT :: [a] -> a
thirdHT xs = head (tail (tail xs))

thirdIdx :: [a] -> a
thirdIdx xs = xs !! 2

thirdPat :: [a] -> a
thirdPat (_:_:x:_) = x
thirdPat _         = error "thirdPat: fewer than 3 elements"

mult :: Int -> Int -> Int -> Int
mult x y z = x * y * z

applyTwice :: (a -> a) -> a -> a
applyTwice f x = f (f x)

compose :: (b -> c) -> (a -> b) -> a -> c
compose f g x = f (g x)
```

**As-Patterns, Nested Patterns & Debug Fixes:**
```haskell
capital :: String -> String
capital ""          = "Empty string!"
capital whole@(x:_) = "The first letter of " ++ whole ++ " is " ++ [x]

hasSecondA :: String -> Bool
hasSecondA (_:'a':_) = True
hasSecondA _         = False

thirdOfSecond :: [[a]] -> a
thirdOfSecond (_:(_:_:x:_):_) = x
thirdOfSecond _               = error "thirdOfSecond: shape too small"

-- Debug fixes:
headFixed :: [a] -> a
headFixed (x:_) = x
headFixed []    = error "headFixed: empty list"

goodRead :: Int
goodRead = read "123"

goodMix :: Integer
goodMix = 5 + (6 :: Integer)

totalSecond :: [a] -> a
totalSecond (_:x:_) = x
totalSecond _       = error "totalSecond: fewer than 2 elements"
```

</details>
