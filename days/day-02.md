[← Day 01](day-01.md) | [Index](../README.md) | [Day 03 →](day-03.md)

# Day 02 — Static Types, Lists, Ranges & Tuples

- **Phase:** 1 — Core Foundations, Recursion, Pattern Matching & Typeclasses
- **Syllabus:** Week 2 (Lectures 4–5, Lab 2 + Solution, Practice Sheet 3)
- **Slides & PDFs:** [Haskell_Lecture_4.pdf](../slides/Week%202%20Lectures/Haskell_Lecture_4.pdf), [Haskell_Lecture_5.pdf](../slides/Week%202%20Lectures/Haskell_Lecture_5.pdf), [Basic_Practice_Exercise_Sheet_3.pdf](../slides/Week%202%20Lectures/Basic_Practice_Exercise_Sheet_3.pdf), [Week_2_Lab_2.pdf](../slides/Week%202%20Lectures/Week_2_Lab_2.pdf), [Week_2_Lab_2_Solution.pdf](../slides/Week%202%20Lectures/Week_2_Lab_2_Solution.pdf)
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) (§§2.4, 4.1, 6.1)
- **Target Time:** 1.5–2 hours

---

## 1. Reading Material

- **Course Slides & Labs:**
  - [Haskell_Lecture_4.pdf](../slides/Week%202%20Lectures/Haskell_Lecture_4.pdf) — Static typing, Hindley–Milner type inference, `Int` vs `Integer`, `Float` vs `Double`, `()`, type variables `[a] -> a`.
  - [Haskell_Lecture_5.pdf](../slides/Week%202%20Lectures/Haskell_Lecture_5.pdf) — `let` in GHCi, lists, `(:)` vs `(++)`, lexicographical list comparison, list functions, infinite lists, Texas ranges.
  - [Basic_Practice_Exercise_Sheet_3.pdf](../slides/Week%202%20Lectures/Basic_Practice_Exercise_Sheet_3.pdf) — Cons desugaring, `O(1)` vs `O(n)`, boundary cases, range traps.
  - [Week_2_Lab_2.pdf](../slides/Week%202%20Lectures/Week_2_Lab_2.pdf) & [Week_2_Lab_2_Solution.pdf](../slides/Week%202%20Lectures/Week_2_Lab_2_Solution.pdf) — Safe indexing with `Maybe` (`safeFourth`), laziness, ranges.
- **Supplementary Reading (Optional):**
  - *Programming in Haskell* (Hutton, 2nd ed.): Ch. 3 (§§3.5–3.7).
  - *Learn You a Haskell for Great Good!* (LYAH): Ch. 1 (*An Intro to Lists*, *Texas Ranges*, *Tuples*) & Ch. 2 (*Types and Typeclasses*).

---

## 2. How It Works

### Static Types, Type Inference & Type Variables
- **Static Typing:** Every expression has a fixed type checked at compile time—no runtime type errors if it compiles.
- **Hindley–Milner Type Inference:** GHC automatically infers the most general type for an expression (inspect via `:t expr`), though explicit signatures on top-level functions remain best practice.
- **Unit Type `()`:** Has a single value `()`. Tuple types depend on both arity and element types, so `(Int, Char)` and `(Int, Char, Bool)` are completely different types.
- **Type Variables (Parametric Polymorphism):** Lowercase letters like `a` stand for *any* type:
  - `head :: [a] -> a`
  - `[] :: [a]` (polymorphic empty list)
  - Note on Lab 2 Solution typo: the PDF writes `(1, 'a', True) :: (Num a, Char, Bool)`, which is invalid syntax; the true GHCi type uses a constraint arrow: `Num a => (a, Char, Bool)`.

### Lists: Structure, Cons `(:)` vs Append `(++)`, & Comparison
Lists in Haskell are **homogeneous, immutable, singly linked, and lazy**.
- **Cons sugar:** `[1, 2, 3, 4]` is syntactic sugar for `1 : 2 : 3 : 4 : []` (`(:)` is right-associative, precedence 5).
- **`(:)` vs `(++)`:**
  - `x : xs` prepends one element to the front in **$O(1)$** time.
  - `xs ++ ys` concatenates two lists in **$O(n)$** time (where $n = \text{length}\; xs$), because it must traverse and rebuild the left spine `xs`. Both sides of `(++)` must be lists (`[1, 2, 3] ++ [4]`, never `[1, 2, 3] ++ 4`).
- **Nested empty lists:**
  - `[]` (0 elements), `[[]]` (1 empty list), `[[], []]` (2 empty lists), `[[[]], [[], []]]` (nested). Sublists may differ in length, but all inner elements must share the same type.
- **Lexicographical Comparison:** `<`, `<=`, `>`, `>=`, `==` compare lists element-by-element from left to right:
  - `[3, 2, 1] > [2, 10, 100]` $\rightarrow$ `True` (because `3 > 2` at the head).
  - `[7, 5, 2] > [7, 5]` $\rightarrow$ `True` (matching prefix: longer list wins).

### Essential List Functions & Infinite Lists
- **Partial destructors (throw runtime exceptions on `[]` or out-of-bounds):**
  - `head` (first), `tail` (all but first), `last` (last), `init` (all but last), `(!!)` (0-based index: `"Steve Buscemi" !! 6 == 'B'`), `maximum`, `minimum`.
- **Safe inspection & slicing:**
  - `null` (`True` iff `[]`), `length`, `take n xs`, `drop n xs`, `reverse`, `sum`, `product`, ``x `elem` xs``.
  - `take 0 xs == []`; `take 100 [1, 2] == [1, 2]`; `drop 100 [1, 2] == []`.
- **Infinite lists & Laziness:**
  - `cycle xs` repeats `xs` forever; `repeat x` repeats `x` forever; `replicate n x` creates a *finite* list of `n` copies.
  - Laziness evaluates only what is demanded: `take 5 (cycle "AB")` returns `"ABABA"` immediately, whereas `length (cycle "AB")` diverges because `length` must walk the entire list spine (`Ctrl + C` aborts in GHCi).
- **`let` in GHCi:** `let primes = [2, 3, 5, 7, 11]` binds a temporary variable in the REPL.

### Texas Ranges & Their 3 Classic Pitfalls
- Syntax: `[1..20]`, `['a'..'z']`, stepped `[2, 4 .. 20]`, infinite `[13, 26 ..]`.
- **Pitfall 1 — Descending without a step:** `[20..1]` evaluates to `[]` (default step is `+1`). You must give the second element: `[20, 19 .. 1]`.
- **Pitfall 2 — Non-linear sequences:** `[1, 2, 4, 8 .. 100]` is a syntax/semantic trap—Wait: Haskell only accepts *at most two* numbers before `..` (`[a, b .. c]`), so `[1, 2, 4, 8 .. 100]` is a **parse error**, and even `[1, 2 .. 100]` infers linear step `2 - 1 = 1`, producing `[1..100]`, not powers of 2!
- **Pitfall 3 — Floating-point drift:** `[0.1, 0.3 .. 1]` produces `[0.1, 0.3, 0.5, 0.7, 0.8999999999999999, 1.0999999999999999]`. Never use `Float`/`Double` in ranges.

### `Maybe` Preview (Lab 2)
`data Maybe a = Nothing | Just a` represents an optional value without crashing:
```haskell
safeFourth :: [a] -> Maybe a
safeFourth xs
  | null (drop 3 xs) = Nothing
  | otherwise        = Just (head (drop 3 xs))
```

### Key Tricks for Today's Practice
- **Second-to-last element:** `last (init xs)` or `xs !! (length xs - 2)` (guard `length xs < 2` for safety).
- **Avoid `length` on potentially infinite lists:** `null (drop 3 xs)` checks "length $\le 3$" in $O(1)$ steps (only inspects up to 4 cons cells), whereas `length xs < 4` would hang on an infinite list!
- **Wait on full `Day02.hs` test suite:** Functions like `safetailPat`, `thirdPat`, and `applyTwice` in [Day02.hs](../practise/Day02.hs) use pattern matching and higher-order functions covered in Days 06–07; today do the self-contained GHCi drills plus optional warmup on `halve`, `thirdHT`, and `thirdIdx`.

---

## 3. Practice Questions

> **Practice Mode:** Self-contained GHCi & script drills (plus optional warmup on `halve`, `thirdHT`, `thirdIdx` in [Day02.hs](../practise/Day02.hs); full `./tests/run_day.sh 02` passes on [Day 06](day-06.md)).

0. **Predict Before Running:** Without opening GHCi, predict the result or error of:
   - `1 : 2 : [3, 4]` vs `[1, 2] ++ 3`
   - `[7, 5, 2] > [7, 5]` vs `[3, 2, 1] > [2, 10, 100]`
   - `[20..1]` vs `[20, 19 .. 1]`
   - `take 5 (cycle "AB")` vs `length (cycle "AB")`
   - `take 10 (drop 3 [1..5])`
   <details>
   <summary>Prediction Answers</summary>

   - `1 : 2 : [3, 4]` $\rightarrow$ `[1,2,3,4]`; `[1, 2] ++ 3` $\rightarrow$ type error (`3` is not a list; should be `[3]`).
   - `[7, 5, 2] > [7, 5]` $\rightarrow$ `True` (longer wins on equal prefix); `[3, 2, 1] > [2, 10, 100]` $\rightarrow$ `True` (`3 > 2`).
   - `[20..1]` $\rightarrow$ `[]`; `[20, 19 .. 1]` $\rightarrow$ `[20,19,...,1]`.
   - `take 5 (cycle "AB")` $\rightarrow$ `"ABABA"`; `length (cycle "AB")` $\rightarrow$ infinite loop (press `Ctrl+C` in GHCi).
   - `take 10 (drop 3 [1..5])` $\rightarrow$ `[4,5]`.

   </details>

1. **Cons Desugaring & Nested Lists (GHCi):**
   - Rewrite `[1, 2, 3, 4]` using only `(:)` and `[]`, and check `[[[]], [[], []]]` with `:t`.
   - Test `let` bindings in GHCi to build `[2, 4 .. 20]` and descending multiples of 3 from `30` down to `3`.
2. **Safe List Indexing (`safeFourth`, `secondToLast`):** In a scratch `.hs` file, write:
   - `safeFourth :: [a] -> Maybe a` that works on **both finite and infinite** lists (`safeFourth [1..] == Just 4`) without calling `length`.
   - `secondToLast :: [a] -> a` using `init` and `last` (guarding lists of length `< 2`).
3. **Optional `Day02.hs` Warmup:** Implement `halve :: [a] -> ([a], [a])` (using `splitAt` or `take`/`drop` + `length xs `div` 2`), `thirdHT :: [a] -> a` (using `head`/`tail`), and `thirdIdx :: [a] -> a` (using `(!!)`).
4. **Debug the Broken Code:** Load the broken snippet below in GHCi with `:set -Wall` and fix all errors:
   ```haskell
   appendOne xs = xs ++ 1
   countDown = [10..1]
   powersOfTwo = [1, 2, 4, 8 .. 64]
   badTuple = (1, 'a', True) :: (Num a, Char, Bool)
   ```
- **Edge Cases to Test:** `safeFourth []`, `safeFourth [1, 2, 3]`, `safeFourth [1..]`, `secondToLast [1]` (raises clean `error`), `halve []`, `halve [1, 2, 3]`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> safeFourth [10, 20, 30]
Nothing
> safeFourth [10, 20, 30, 40, 50]
Just 40
> safeFourth [1..]
Just 4
> secondToLast [10, 20, 30]
20
> halve [1..6]
([1,2,3],[4,5,6])
> thirdHT [10, 20, 30, 40]
30
> thirdIdx [10, 20, 30, 40]
30
```

</details>

<details>
<summary>Solutions</summary>

1. **Cons & Nested Lists:**
   ```haskell
   -- [1, 2, 3, 4] == 1 : (2 : (3 : (4 : []))) == 1 : 2 : 3 : 4 : []
   -- :t [[[]], [[], []]]  ==>  [[[a]]]
   -- Descending multiples of 3: [30, 27 .. 3]
   ```
2. **Safe List Indexing:**
   ```haskell
   safeFourth :: [a] -> Maybe a
   safeFourth xs
     | null (drop 3 xs) = Nothing
     | otherwise        = Just (head (drop 3 xs))

   secondToLast :: [a] -> a
   secondToLast xs
     | length xs < 2 = error "secondToLast: fewer than 2 elements"
     | otherwise     = last (init xs)
   ```
3. **Optional `Day02.hs` Warmup:**
   ```haskell
   halve :: [a] -> ([a], [a])
   halve xs = splitAt (length xs `div` 2) xs

   thirdHT :: [a] -> a
   thirdHT xs = head (tail (tail xs))

   thirdIdx :: [a] -> a
   thirdIdx xs = xs !! 2
   ```
4. **Debug the Broken Code:**
   ```haskell
   appendOne :: Num a => [a] -> [a]
   appendOne xs = xs ++ [1]

   countDown :: [Int]
   countDown = [10, 9 .. 1]

   -- Linear ranges cannot produce geometric sequences; use powers via map/comprehension:
   powersOfTwo :: [Int]
   powersOfTwo = [2 ^ k | k <- [0..6 :: Int]]

   goodTuple :: Num a => (a, Char, Bool)
   goodTuple = (1, 'a', True)
   ```

</details>
