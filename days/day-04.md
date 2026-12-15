[← Day 03](day-03.md) | [Index](../README.md) | [Day 05 →](day-05.md)

# Day 04 — Mathematical Induction, Recursive Functions & Guards

- **Phase:** 1 — Core Foundations, Recursion, Pattern Matching & Typeclasses
- **Syllabus:** Week 3 (Lectures 7–9, `Mathematical_Induction_Examples.pdf`, Lab 3 + Solution)
- **Slides & PDFs:** [Haskell_Lecture_7.pdf](../slides/Week%203%20Lectures/Haskell_Lecture_7.pdf), [Mathematical_Induction_Examples.pdf](../slides/Week%203%20Lectures/Mathematical_Induction_Examples.pdf), [Haskell_Lecture_8.pdf](../slides/Week%203%20Lectures/Haskell_Lecture_8.pdf), [Haskell_Lecture_9.pdf](../slides/Week%203%20Lectures/Haskell_Lecture_9.pdf), [Week_3_Lab_3.pdf](../slides/Week%203%20Lectures/Week_3_Lab_3.pdf), [Week_3_Lab_3_Solution.pdf](../slides/Week%203%20Lectures/Week_3_Lab_3_Solution.pdf)
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) (§§2.2, 7.1, 8.1)
- **Target Time:** 2 hours

---

## 1. Reading Material

- **Course Slides & Labs:**
  - [Haskell_Lecture_7.pdf](../slides/Week%203%20Lectures/Haskell_Lecture_7.pdf) — Mathematical induction (domino analogy, 4-step structure, 5 examples) and mapping induction to Haskell recursion.
  - [Mathematical_Induction_Examples.pdf](../slides/Week%203%20Lectures/Mathematical_Induction_Examples.pdf) — Handwritten algebraic induction proofs (Gauss sum & geometric series).
  - [Haskell_Lecture_8.pdf](../slides/Week%203%20Lectures/Haskell_Lecture_8.pdf) — Inductive vs non-inductive functions, multiple base cases (`fib`, `isSorted`, `take'`, `drop'`, `zip'`), `concat'`, `range`.
  - [Haskell_Lecture_9.pdf](../slides/Week%203%20Lectures/Haskell_Lecture_9.pdf) — Guards `|`, `otherwise`, `where`, `error`, guards vs `if/then/else`.
  - [Week_3_Lab_3.pdf](../slides/Week%203%20Lectures/Week_3_Lab_3.pdf) & [Week_3_Lab_3_Solution.pdf](../slides/Week%203%20Lectures/Week_3_Lab_3_Solution.pdf) — `sumDigits`, `toBinary`, `toRoman`, `insertSorted`, `removeConsec`, `isPalin`.
- **Supplementary Reading (Optional):**
  - *Programming in Haskell* (Hutton, 2nd ed.): Ch. 4 (§4.3 Guarded equations), Ch. 6 (Recursive Functions).
  - *Learn You a Haskell for Great Good!* (LYAH): Ch. 3 (*Guards, guards!*, *Where!?*) & Ch. 4 (*Hello Recursion!*).

---

## 2. How It Works

### Mathematical Induction (4-Step Exam Template)
To prove a statement $P(n)$ holds for all integers $n \ge n_0$:
1. **Base Case:** Prove $P(n_0)$ directly.
2. **Inductive Hypothesis (IH):** Assume $P(k)$ holds for an arbitrary integer $k \ge n_0$.
3. **Inductive Step:** Using the IH, show $P(k + 1)$ holds (usually by rewriting the LHS of $P(k + 1)$ to expose $P(k)$).
4. **Conclusion:** By mathematical induction, $P(n)$ holds for all $n \ge n_0$.

**5 Covered Examples (`Lecture 7` & `Mathematical_Induction_Examples.pdf`):**
- Gauss sum: $\sum_{i=1}^n i = \frac{n(n+1)}{2}$ ($n \ge 1$)
- Geometric series: $\sum_{i=0}^n r^i = \frac{r^{n+1}-1}{r-1}$ ($r \neq 1, n \ge 0$)
- Odd numbers sum: $1 + 3 + \dots + (2n-1) = n^2$ ($n \ge 1$)
- Divisibility: $2 \mid (n^2 + n)$ ($n \ge 1$)
- Inequality: $2^n > n$ ($n \ge 1$)

### Connecting Induction to Recursive Functions
A recursive definition mirrors an inductive proof:
- **Base case equation(s)** handle the smallest constructor/value (`0`, `[]`).
- **Inductive step equation** assumes the recursive call returns the right answer for a smaller input (`n - 1`, `xs`):
  ```haskell
  sumNumbers :: (Eq a, Num a) => a -> a
  sumNumbers 0 = 0
  sumNumbers n = n + sumNumbers (n - 1)
  ```
  *(Notice `(Eq a, Num a)` is required because matching the literal pattern `0` uses `(==)`!)*
- **Inductive vs Non-Inductive (`Lecture 8`):** Functions without self-recursion (`isEmpty`, `headList`, `double`, `isPositive`) are *non-inductive*; functions that reduce an input toward base cases (`factorial`, `lengthList`, `reverseList`, `contains`, `isSorted`, `fib`, `take'`, `drop'`, `zip'`, `concat'`, `range`) are *inductive*.

### Multiple Base Cases & Structural Patterns
Many list/numeric recursions require **more than one base case**:
```haskell
isSorted :: Ord a => [a] -> Bool
isSorted []       = True
isSorted [_]      = True
isSorted (x:y:ys) = x <= y && isSorted (y:ys)

take' :: Int -> [a] -> [a]
take' 0 _      = []
take' _ []     = []
take' n (x:xs) = x : take' (n - 1) xs
```
*(In `isSorted`, forgetting `[_]` causes a runtime crash on every non-empty list when it reaches the last element!)*

### Guards (`|`), `otherwise`, `where`, and `error`
```haskell
bmiCategory :: Double -> Double -> String
bmiCategory weight height
  | bmi <= 18.5 = "Underweight"
  | bmi <= 25.0 = "Normal weight"
  | bmi <= 30.0 = "Overweight"
  | otherwise   = "Obese"
  where
    bmi = weight / (height ^ (2 :: Int))
```
*(Slide note: Lecture 9 Slide 7 OCR printed `height * 2` on the code line even though the worked example calculated `70 / (1.75^2) = ~22.86`. Always use `height ^ 2`.)*

| Feature | Guards (`\| ... = ...`) | `if ... then ... else ...` |
|---|---|---|
| Best for | 3+ Boolean conditions + pattern matching | Simple inline binary choice |
| Scope | Function definitions and `case` branches only | **Expression**: usable anywhere (e.g. inside lists) |
| Catch-all | `otherwise` (which is just `True`) | Mandatory `else` branch |

- **`error :: String -> a`:** Halts execution with a runtime exception message (polymorphic return type `a` lets it fit any branch).

### Key Tricks for Today's Practice
- **Guard negative counts in `myReplicate` & `myIndex`:** In `Day04.hs`, `myReplicate (-2) 'a'` must return `[]` (`| n <= 0 = []`), not loop forever subtracting from `-2`! Likewise, `myIndex` must check `n < 0` or `[]`.
- **Two-element lookahead in `removeConsec`:** Match `(x:y:ys)` and keep `y` in the recursive call: `if x == y then removeConsec (y:ys) else x : removeConsec (y:ys)`.
- **Numeric digit recursion (`sumDigits`):** Base case `n < 10 = n`, step `(n `mod` 10) + sumDigits (n `div` 10)`.
- **Split schedule for `Day04.hs`:** Today implement **Part 1** of [Day04.hs](../practise/Day04.hs) (`myAnd`, `myConcat`, `myReplicate`, `myIndex`, `myElem`); the tail-recursive & Lab 4 functions finish on [Day 05](day-05.md).

---

## 3. Practice Questions

> **Starter File:** Part 1 of [Day04.hs](../practise/Day04.hs) (`myAnd`, `myConcat`, `myReplicate`, `myIndex`, `myElem`) + self-contained induction & Lab 3 drills. *(Full `./tests/run_day.sh 04` suite completes on [Day 05](day-05.md).)*

0. **Predict Before Running:** Predict the result (or failure) of:
   - `myAnd []`
   - `myReplicate (-2) 'a'` (with `n <= 0` base case vs `0` only)
   - `bmiCategory 70 1.75`
   - `removeConsec "aaabcca"`
   - For $P(n): 1 + 3 + \dots + (2n-1) = n^2$, what is the LHS added term in the inductive step $P(k) \implies P(k+1)$?
   <details>
   <summary>Prediction Answers</summary>

   - `myAnd []` $\rightarrow$ `True` (identity of `&&`).
   - With `n <= 0`: `""`; with `0` only: infinite recursion (`-2 -> -3 -> ...`).
   - `bmiCategory 70 1.75` $\rightarrow$ `"Normal weight"` (`70 / 3.0625 ≈ 22.86`).
   - `removeConsec "aaabcca"` $\rightarrow$ `"abca"`.
   - Adding the $(k+1)$-th odd number `2(k+1) - 1 = 2k + 1` gives $k^2 + (2k + 1) = (k + 1)^2$.

   </details>

1. **Written Mathematical Induction Proofs:** Write complete 4-step proofs (Base Case, IH, Step, Conclusion) for:
   - (a) $\sum_{i=1}^n (2i - 1) = n^2$ for all $n \ge 1$.
   - (b) $n^2 + n$ is even for all integers $n \ge 1$.
2. **Structural Recursion ([Day04.hs](../practise/Day04.hs) Part 1):** Implement and test in GHCi:
   - `myAnd :: [Bool] -> Bool`
   - `myConcat :: [[a]] -> [a]`
   - `myReplicate :: Int -> a -> [a]`
   - `myIndex :: [a] -> Int -> a`
   - `myElem :: Eq a => a -> [a] -> Bool`
3. **Lab 3 Guards, `where`, & Recursion Drills:** In a scratch `.hs` file, implement:
   - `bmiCategory :: Double -> Double -> String` (using guards + `where`)
   - `sumDigits :: Int -> Int`
   - `insertSorted :: Ord a => a -> [a] -> [a]`
   - `removeConsec :: Eq a => [a] -> [a]`
4. **Debug the Broken Code:** Load into GHCi with `:set -Wall` and fix all warnings/bugs:
   ```haskell
   isSortedBad [] = True
   isSortedBad (x:y:ys) = x <= y && isSortedBad (y:ys)

   sumDown 0 = 0
   sumDown n = n + sumDown (n - 1) -- test what happens for sumDown (-1) and type signature!
   ```
- **Edge Cases to Test:** `myAnd []`, `myConcat [[], [1], []]`, `myReplicate 0 'x'`, `myReplicate (-3) 'x'`, `myIndex "abc" 0`, `sumDigits 0`, `removeConsec ""`, `removeConsec "a"`, `insertSorted 5 []`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> myAnd [True, True]
True
> myAnd [True, False]
False
> myConcat [[1,2],[],[3]]
[1,2,3]
> myReplicate 3 'a'
"aaa"
> myReplicate (-2) 'a'
""
> myIndex "abc" 1
'b'
> myElem 'b' "abc"
True
> bmiCategory 70 1.75
"Normal weight"
> sumDigits 942
15
> insertSorted 4 [1, 2, 5, 7]
[1,2,4,5,7]
> removeConsec "aaabbbcca"
"abca"
```

</details>

<details>
<summary>Solutions</summary>

1. **Mathematical Induction Proofs:**
   - **(a) Odd numbers sum:**
     - *Base Case ($n = 1$):* LHS $= 2(1) - 1 = 1$. RHS $= 1^2 = 1$. Holds.
     - *IH:* Assume $1 + 3 + \dots + (2k - 1) = k^2$ for arbitrary $k \ge 1$.
     - *Inductive Step ($n = k + 1$):*
       $$1 + 3 + \dots + (2k - 1) + (2(k+1) - 1) \stackrel{\text{IH}}{=} k^2 + 2k + 1 = (k + 1)^2.$$
     - *Conclusion:* Holds for all $n \ge 1$.
   - **(b) $n^2 + n$ is even:**
     - *Base Case ($n = 1$):* $1^2 + 1 = 2 = 2(1)$, even. Holds.
     - *IH:* Assume $k^2 + k = 2m$ for some integer $m$ ($k \ge 1$).
     - *Inductive Step ($n = k + 1$):*
       $$(k+1)^2 + (k+1) = k^2 + 2k + 1 + k + 1 = (k^2 + k) + 2(k + 1) \stackrel{\text{IH}}{=} 2m + 2(k + 1) = 2(m + k + 1),$$
       which is divisible by $2$.
     - *Conclusion:* Holds for all $n \ge 1$.
2. **`Day04.hs` Part 1:**
   ```haskell
   myAnd :: [Bool] -> Bool
   myAnd []     = True
   myAnd (b:bs) = b && myAnd bs

   myConcat :: [[a]] -> [a]
   myConcat []       = []
   myConcat (xs:xss) = xs ++ myConcat xss

   myReplicate :: Int -> a -> [a]
   myReplicate n x
     | n <= 0    = []
     | otherwise = x : myReplicate (n - 1) x

   myIndex :: [a] -> Int -> a
   myIndex []     _ = error "myIndex: index out of bounds"
   myIndex (x:_)  0 = x
   myIndex (_:xs) n
     | n < 0     = error "myIndex: negative index"
     | otherwise = myIndex xs (n - 1)

   myElem :: Eq a => a -> [a] -> Bool
   myElem _ [] = False
   myElem y (x:xs)
     | y == x    = True
     | otherwise = myElem y xs
   ```
3. **Lab 3 Drills:**
   ```haskell
   bmiCategory :: Double -> Double -> String
   bmiCategory weight height
     | bmi <= 18.5 = "Underweight"
     | bmi <= 25.0 = "Normal weight"
     | bmi <= 30.0 = "Overweight"
     | otherwise   = "Obese"
     where
       bmi = weight / (height ^ (2 :: Int))

   sumDigits :: Int -> Int
   sumDigits n
     | n < 0     = sumDigits (-n)
     | n < 10    = n
     | otherwise = (n `mod` 10) + sumDigits (n `div` 10)

   insertSorted :: Ord a => a -> [a] -> [a]
   insertSorted x [] = [x]
   insertSorted x (y:ys)
     | x <= y    = x : y : ys
     | otherwise = y : insertSorted x ys

   removeConsec :: Eq a => [a] -> [a]
   removeConsec []  = []
   removeConsec [x] = [x]
   removeConsec (x:y:ys)
     | x == y    = removeConsec (y:ys)
     | otherwise = x : removeConsec (y:ys)
   ```
4. **Debug Fixes:**
   ```haskell
   isSortedGood :: Ord a => [a] -> Bool
   isSortedGood []       = True
   isSortedGood [_]      = True
   isSortedGood (x:y:ys) = x <= y && isSortedGood (y:ys)

   sumDown :: (Ord a, Num a) => a -> a
   sumDown n
     | n <= 0    = 0
     | otherwise = n + sumDown (n - 1)
   ```

</details>
