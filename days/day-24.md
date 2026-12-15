[← Day 23](day-23.md) | [Index](../README.md) | [Day 25 →](day-25.md)

# Day 24 — Sample Question Paper Part I (Q1–Q6: Sorting, I/O, ADTs, Recursion & Euclid)

- **Phase:** 5 — Sample Paper Walkthroughs, Timed Mocks & Exam Polishing
- **Syllabus:** `Sample Question Paper.pdf` (Questions 1–6)
- **Slides & PDFs:** [Sample Question Paper.pdf](../slides/Sample%20Question%20Paper/Sample%20Question%20Paper.pdf)
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) (§11)
- **Target Time:** 1.5–2 hours (15 minutes per question × 6 = 90 min timed drill + review)

---

## 1. Reading Material

- **Exam Paper:** [Sample Question Paper.pdf](../slides/Sample%20Question%20Paper/Sample%20Question%20Paper.pdf) — read **General Notes** (Page 1) and **Questions 1–6** (Pages 2–3).
- **Reference Summary:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) (§11 *Sample Question Paper Patterns & Exam Strategy*).

---

## 2. How It Works

### Official COMP2312 Exam Format & Submission Rules
- **Duration:** **150 minutes** (2.5 hours), **closed-book**, lab computers only (Notepad++ / VS Code + GHCi).
- **Structure:** **10 compulsory questions × `[10]` marks = 100 marks**.
- **Submission Format:** Collect your answers into a **single `.docx` or `.txt` file** containing **BOTH**:
  1. Clean, non-redundant `.hs` scripts (clearly numbered Q1–Q10), **and**
  2. GHCi execution transcripts showing your tests and outputs.

### Blueprint & Traps for Q1–Q6

| Q# | Topic | Key Exam Requirement | Classic Trap to Avoid |
|---|---|---|---|
| **Q1** | `quicksort` & `quicksortDesc` | Polymorphic `Ord a => [a] -> [a]`; `main` prints ascending and descending on a **10-element** list | Using `<` and `>` without `<=`/`>=` silently **drops duplicates** equal to pivot `x`! |
| **Q2** | I/O + Guards | Read user score (`readLn`/`getLine`), output scholarship: `<60` fail/not eligible, `60–75` `25%`, `76–85` `60%`, `>85` `80%` | Reading with `getLine` gives `String` (must `read`); missing boundary check for `<0` or `>100` |
| **Q3** | Custom `data User` + `map` | Prefix `"Mr."` if `age > 30`, `"Ms."` if `age <= 30` using `map`, pattern matching, and `data User` | Forgetting `deriving (Show)` on `data User` so GHCi cannot print the result list |
| **Q4** | List/String Recursion | Determine if a `[String]` contains palindromes using **pattern matching and recursion** per word | Writing only `any (\w -> w == reverse w)` ignores the explicit "pattern matching & recursion" hint |
| **Q5** | Basic `Int` Recursion | `reverseCount :: Int -> Int` summing $n + (n-1) + \dots + 0$ (`reverseCount 5 == 15`) | Missing `n <= 0` guard causes infinite recursion on negative inputs |
| **Q6** | Euclid GCD (`Int -> Int -> Int`) | Repeated subtraction: `a == b -> a`; else subtract smaller from larger and recurse (`euclid 6 27 == 3`) | Calling `euclid 0 5` loops forever if `a <= 0 \|\| b <= 0` is not guarded |

### Key Tricks for Today's Practice
- **Always write explicit type signatures:** Examiners check polymorphism (`quicksortDesc :: (Ord a) => [a] -> [a]`) and exact requested signatures (`reverseCount :: Int -> Int`, `euclid :: Int -> Int -> Int`).
- **Keep duplicate pivots in Quicksort:** Use `[a | a <- xs, a >= x] ++ [x] ++ [a | a <- xs, a < x]` (one side inclusive, one side strict) so repeated elements are preserved.
- **Test GHCi outputs immediately:** Copy-paste your `:l Q1.hs` and function calls directly from the terminal into your `.txt`/`.docx` answer draft so you never mistype an output.

---

## 3. Practice Questions

> **Self-Contained Sample Paper Drill (15 mins per question)**
>
> [!WARNING]
> **`practise/Day24.hs` and `tests/TestDay24.hs` are OUT OF SCOPE:** They are legacy stubs containing `Parser`. Write your own `SampleQ1_6.hs` (or `Q1.hs`..`Q6.hs`) and run them in GHCi with `:set -Wall`.

0. **Predict Before Running:** Without opening GHCi, predict the bug/output of:
   - `qsBad (x:xs) = qsBad [a | a <- xs, a > x] ++ [x] ++ qsBad [a | a <- xs, a < x]` called on `[3, 5, 3, 1]`
   - `reverseCount (-2)` if only `reverseCount 0 = 0` is given as base case
   - `euclid 0 6` without a `<= 0` guard
   <details>
   <summary>Prediction Answers</summary>

   - Returns `[5, 3, 1]`—the second `3` is **lost** because `a > x` and `a < x` both exclude `a == 3`.
   - **Infinite recursion** (`-2 + (-3) + ...` until stack/int overflow).
   - **Infinite recursion** (`6 - 0 = 6`, repeating `euclid 0 6` forever).

   </details>

1. **Sample Q1 `[10]` (Timed 15 min):** Implement `quicksort :: (Ord a) => [a] -> [a]`, `quicksortDesc :: (Ord a) => [a] -> [a]`, and `main :: IO ()` that sorts a 10-element list (with at least one duplicate) in both ascending and descending order and prints both.

2. **Sample Q2 `[10]` (Timed 15 min):** Implement `scholarship :: Int -> String` and `checkScholarship :: IO ()` (or `main`) that prompts for a course score, reads it, and prints whether the student fails (`< 60`), gets `25%` (`60..75`), `60%` (`76..85`), or `80%` (`> 85`), plus handles invalid scores (`< 0` or `> 100`).

3. **Sample Q3 `[10]` (Timed 15 min):** Define a custom `data User` holding name and age, and write `prefixUsers :: [User] -> [User]` using `map` and pattern matching so users with `age > 30` are prefixed with `"Mr. "` and `age <= 30` with `"Ms. "`.

4. **Sample Q4 `[10]` (Timed 15 min):** Write `isPalindrome :: String -> Bool` and `hasPalindromes :: [String] -> Bool` using **pattern matching and recursion** (do not rely solely on `reverse`) to check whether a list of strings contains at least one palindrome.

5. **Sample Q5 `[10]` (Timed 15 min):** Define `reverseCount :: Int -> Int` returning $n + (n-1) + \dots + 0$ safely for any `Int` (returning `0` for `n <= 0`).

6. **Sample Q6 `[10]` (Timed 15 min):** Define `euclid :: Int -> Int -> Int` using repeated subtraction (`a == b`, `a > b`, `otherwise`) with a guard for non-positive inputs.

7. **Debug the Error:** Fix all compiler/logic bugs in this broken Q1–Q6 snippet:
   ```haskell
   data User = User String Int

   qsDesc [] = []
   qsDesc (x:xs) = qsDesc [a | a <- xs, a > x] ++ [x] ++ qsDesc [a | a <- xs, a < x]

   badQ2 :: IO ()
   badQ2 = do
     s <- getLine
     if s < 60 then putStrLn "Fail" else putStrLn "Pass"

   badEuclid :: Int -> Int -> Int
   badEuclid a b
     | a == b    = a
     | a > b     = badEuclid (a - b) b
     | otherwise = badEuclid a (b - a)
   ```

- **Edge Cases to Test:**
  - `quicksortDesc [5,1,5,9,2,8,3,7,4,6]` retains both `5`s.
  - `scholarship` boundaries: `59`, `60`, `75`, `76`, `85`, `86`, `-1`, `101`.
  - `prefixUsers` on age `30` (`"Ms. "`) vs `31` (`"Mr. "`).
  - `hasPalindromes [] == False`, `hasPalindromes [""] == True`, `hasPalindromes ["a"] == True`, `hasPalindromes ["ab", "abc"] == False`.
  - `reverseCount 0 == 0`, `reverseCount 5 == 15`.
  - `euclid 6 27 == 3`, `euclid 7 7 == 7`, `euclid 17 5 == 1`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
:set -Wall
> quicksort [5,1,9,2,8,3,7,4,6,5 :: Int]
[1,2,3,4,5,5,6,7,8,9]
> quicksortDesc [5,1,9,2,8,3,7,4,6,5 :: Int]
[9,8,7,6,5,5,4,3,2,1]
> prefixUsers [User "Ali" 35, User "Sara" 30]
[User "Mr. Ali" 35,User "Ms. Sara" 30]
> hasPalindromes ["hello", "level", "world"]
True
> reverseCount 5
15
> euclid 6 27
3
```

</details>

<details>
<summary>Solutions (Clean .hs + Sample GHCi Transcript)</summary>

```haskell
-- SampleQ1_6.hs
module SampleQ1_6 where

-- Q1
quicksort :: (Ord a) => [a] -> [a]
quicksort []     = []
quicksort (x:xs) = quicksort [a | a <- xs, a <= x] ++ [x] ++ quicksort [a | a <- xs, a > x]

quicksortDesc :: (Ord a) => [a] -> [a]
quicksortDesc []     = []
quicksortDesc (x:xs) = quicksortDesc [a | a <- xs, a >= x] ++ [x] ++ quicksortDesc [a | a <- xs, a < x]

mainQ1 :: IO ()
mainQ1 = do
  let nums = [14, 3, 27, 8, 14, 42, 1, 19, 7, 30 :: Int]
  putStrLn ("Original:   " ++ show nums)
  putStrLn ("Ascending:  " ++ show (quicksort nums))
  putStrLn ("Descending: " ++ show (quicksortDesc nums))

-- Q2
scholarship :: Int -> String
scholarship score
  | score < 0 || score > 100 = "Invalid score"
  | score < 60               = "Fail - Not eligible for scholarship"
  | score <= 75              = "25% scholarship"
  | score <= 85              = "60% scholarship"
  | otherwise                = "80% scholarship"

mainQ2 :: IO ()
mainQ2 = do
  putStr "Enter course score: "
  score <- readLn :: IO Int
  putStrLn (scholarship score)

-- Q3
data User = User String Int deriving (Show, Eq)

prefixUsers :: [User] -> [User]
prefixUsers = map addPrefix
  where
    addPrefix (User name age)
      | age > 30  = User ("Mr. " ++ name) age
      | otherwise = User ("Ms. " ++ name) age

-- Q4
isPalindrome :: String -> Bool
isPalindrome []  = True
isPalindrome [_] = True
isPalindrome (x:xs)
  | x == last xs = isPalindrome (init xs)
  | otherwise    = False

hasPalindromes :: [String] -> Bool
hasPalindromes []     = False
hasPalindromes (w:ws) = isPalindrome w || hasPalindromes ws

-- Q5
reverseCount :: Int -> Int
reverseCount n
  | n <= 0    = 0
  | otherwise = n + reverseCount (n - 1)

-- Q6
euclid :: Int -> Int -> Int
euclid a b
  | a <= 0 || b <= 0 = error "euclid: inputs must be positive"
  | a == b           = a
  | a > b            = euclid (a - b) b
  | otherwise        = euclid a (b - a)
```

**Debug the Error (Fixes):**
1. Add `deriving (Show)` to `data User = User String Int deriving (Show)`.
2. Change `a > x` to `a >= x` in `qsDesc` so duplicates aren't lost.
3. Replace `s <- getLine` with `s <- readLn :: IO Int` (or `let score = read s :: Int`).
4. Add `| a <= 0 || b <= 0 = error "positive inputs required"` at the top of `badEuclid`.

</details>
