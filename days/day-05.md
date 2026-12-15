[← Day 04](day-04.md) | [Index](../README.md) | [Day 06 →](day-06.md)

# Day 05 — Mutual Recursion, Tail Recursion & Accumulators

- **Phase:** 1 — Core Foundations, Recursion, Pattern Matching & Typeclasses
- **Syllabus:** Week 4 (Lecture 10, Lab 4 + Solution)
- **Slides & PDFs:** [Haskell_Lecture_10.pdf](../slides/Week%204%20Lectures/Haskell_Lecture_10.pdf), [Week_4_Lab_4.pdf](../slides/Week%204%20Lectures/Week_4_Lab_4.pdf), [Week_4_Lab_4_Solution.pdf](../slides/Week%204%20Lectures/Week_4_Lab_4_Solution.pdf)
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) (§§7.1, 6.2)
- **Target Time:** 2 hours

---

## 1. Reading Material

- **Course Slides & Labs:**
  - [Haskell_Lecture_10.pdf](../slides/Week%204%20Lectures/Haskell_Lecture_10.pdf) — Iteration via recursion, mutual recursion (`isEven`/`isOdd`, `takeEven`/`takeOdd`, Hofstadter `female`/`male`, `makeUpper`/`makeLower`), head vs tail recursion, TCO, accumulator pattern (`go ... acc`).
  - [Week_4_Lab_4.pdf](../slides/Week%204%20Lectures/Week_4_Lab_4.pdf) & [Week_4_Lab_4_Solution.pdf](../slides/Week%204%20Lectures/Week_4_Lab_4_Solution.pdf) — `mergeSort`, `towersOfHanoi`, `permutations`, `subsetSum`, `fibTR`, `binarySearch`.
- **Supplementary Reading (Optional):**
  - *Programming in Haskell* (Hutton, 2nd ed.): Ch. 6 (§6.5 Mutual recursion, `merge`/`msort`).
  - *Learn You a Haskell for Great Good!* (LYAH): Ch. 4 (*Hello Recursion!* — `quicksort`, thinking recursively).

---

## 2. How It Works

### Iteration Without Loops & Mutual Recursion
Haskell has **no `while` or `for` loops**; repetition is expressed with recursion. Unlike Java—where deep recursion pushes stack frames until `StackOverflowError`—tail-recursive Haskell functions execute in constant stack space via **Tail Call Optimization (TCO)**.

**Mutual Recursion:** Two or more functions defined in terms of each other (must share base cases so recursion terminates):
```haskell
import Data.Char (toUpper, toLower)

myEven :: Int -> Bool
myEven 0 = True
myEven n = myOdd (n - 1)

myOdd :: Int -> Bool
myOdd 0 = False
myOdd n = myEven (n - 1)

makeUpper :: String -> String
makeUpper []     = []
makeUpper (c:cs) = toUpper c : makeLower cs

makeLower :: String -> String
makeLower []     = []
makeLower (c:cs) = toLower c : makeUpper cs
```
Other Lecture 10 examples: `takeEven`/`takeOdd` (extract even/odd-indexed elements) and Hofstadter `female`/`male` (`female 0 = 1`, `male 0 = 0`, `female n = n - male (female (n-1))`, `male n = n - female (male (n-1))`).

### Head Recursion vs Tail Recursion & The Accumulator Pattern
- **Head Recursion:** Recursive call happens *before* combining its result (`factorial n = factorial (n - 1) * n`, `sumList (x:xs) = sumList xs + x`). Pending work stays on the stack until the base case returns.
  *(Slide typo note: Lecture 10 Page 22 is titled "Tail Recursive Sum of List" above `sumList (x:xs) = sumList xs + x`—that code is actually **head-recursive**!)*
- **Tail Recursion:** The recursive call is the **very last operation**—no pending `+`, `*`, or `++` wraps it.
- **Accumulator Pattern (`go ... acc` in `where`):** Carry partial results forward in an extra `acc` parameter; the base case simply returns `acc`:
  ```haskell
  factTR :: Integer -> Integer
  factTR n
    | n < 0     = error "factTR: negative input"
    | otherwise = go n 1
    where
      go 0 acc = acc
      go k acc = go (k - 1) (k * acc)
  ```
- **Why `reverseTR` is a double win:**
  - Naive `reverse (x:xs) = reverse xs ++ [x]` is **$O(n^2)$** because `(++)` traverses the left list at every step.
  - Tail-recursive `reverseTR` uses `(:)` ($O(1)$ prepend) into an accumulator, dropping total time from **$O(n^2)$ to $O(n)$**:
    ```haskell
    reverseTR :: [a] -> [a]
    reverseTR xs = go xs []
      where
        go []     acc = acc
        go (y:ys) acc = go ys (y : acc)
    ```
- **Two accumulators (`fibTR`):** Naive `fib n = fib (n-1) + fib (n-2)` takes exponential $O(2^n)$ time; `go k a b = go (k - 1) b (a + b)` computes `fibTR 50` in $O(n)$ steps!

### Divide-and-Conquer & Backtracking (Lab 4)
- **Merge Sort:** Split the list at the midpoint (`splitAt (length xs `div` 2) xs`), recursively sort each half, and `merge` two sorted lists. Handle `[]` and `[x]` as base cases so `msort` terminates!
- **Towers of Hanoi:** Move `n - 1` disks `src -> aux`, move 1 disk `(src, dst)`, move `n - 1` disks `aux -> dst`.
- **Subset Sum (Backtracking):** Either include `x` (reducing `target - x`) or exclude `x`:
  ```haskell
  subsetSum :: [Int] -> Int -> Bool
  subsetSum _  0 = True
  subsetSum [] _ = False
  subsetSum (x:xs) target = subsetSum xs target || subsetSum xs (target - x)
  ```
- **Lab 4 Notes:** In `permutations`, filtering with `remove x xs` uses `(==)`, so the true type requires `Eq a => [a] -> [[a]]` (the Lab 4 solution omitted `Eq a =>`). In `binarySearch`, avoid list indexing `(!!)` since `(!!) :: [a] -> Int -> a` is $O(n)$ per access.

### Key Tricks for Today's Practice
- **Base cases for `msort`:** Both `msort [] = []` and `msort [x] = [x]` are mandatory! If you omit `[x]`, `length [x] `div` 2 == 0`, so `splitAt 0 [x]` returns `([], [x])` and recurses infinitely!
- **Negative guards on `myEven`/`myOdd`:** Handle `n < 0` with `myEven (-n)` / `myOdd (-n)` so negative inputs terminate cleanly.
- **`maxListTR` on empty lists:** Return `Nothing` on `[]`, and seed the helper `go x xs` with the first element `x` wrapped in `Just` on `(x:xs)`.

---

## 3. Practice Questions

> **Starter File:** [Day04.hs](../practise/Day04.hs) | **Run Tests:** `./tests/run_day.sh 04` (completes both Part 1 from Day 04 and today's tail-recursion/Lab 4 functions!) + self-contained `towersOfHanoi` & `subsetSum` GHCi drills.

0. **Predict Before Running:** Predict the trace/output (or trap) for:
   - `myEven 5` (trace the mutual calls down to `0`)
   - `reverseTR "abc"` (trace `(xs, acc)` at each call of `go`)
   - `fibTR 6` (trace `(k, a, b)` starting from `(6, 0, 1)`)
   - `msort [5]` if the `[x]` base case is omitted
   - `subsetSum [3, 7, 1, 8] 9`
   <details>
   <summary>Prediction Answers</summary>

   - `myEven 5 -> myOdd 4 -> myEven 3 -> myOdd 2 -> myEven 1 -> myOdd 0 -> False`.
   - `go "abc" "" -> go "bc" "a" -> go "c" "ba" -> go "" "cba" -> "cba"`.
   - `(6,0,1) -> (5,1,1) -> (4,1,2) -> (3,2,3) -> (2,3,5) -> (1,5,8) -> (0,8,13) -> 8`.
   - Infinite recursion (`splitAt 0 [5] == ([], [5])`).
   - `True` (`1 + 8 == 9`).

   </details>

1. **Tail Recursion & Mutual Recursion ([Day04.hs](../practise/Day04.hs)):** Implement (combining with Part 1 from Day 04):
   - `factTR :: Integer -> Integer`
   - `reverseTR :: [a] -> [a]`
   - `fibTR :: Int -> Integer`
   - `maxListTR :: Ord a => [a] -> Maybe a`
   - `myEven :: Int -> Bool` and `myOdd :: Int -> Bool` (mutually recursive)
2. **Divide-and-Conquer Sorting ([Day04.hs](../practise/Day04.hs)):** Implement `merge :: Ord a => [a] -> [a] -> [a]` and `msort :: Ord a => [a] -> [a]` using `splitAt (length xs `div` 2) xs`.
3. **Lab 4 Drills (GHCi / Scratch File):** Implement and test:
   - `towersOfHanoi :: Int -> String -> String -> String -> [(String, String)]`
   - `subsetSum :: [Int] -> Int -> Bool`
   - `makeUpper` / `makeLower` (from `Data.Char`) turning `"haskell"` into `"HaSkElL"`.
4. **Debug the Broken Code:** Fix all infinite-loop or logic errors below:
   ```haskell
   msortBad [] = []
   msortBad xs = merge (msortBad l) (msortBad r)
     where (l, r) = splitAt (length xs `div` 2) xs

   revSlowTR []     acc = acc
   revSlowTR (x:xs) acc = revSlowTR xs (acc ++ [x]) -- why is this wrong AND slow?
   ```
- **Edge Cases to Test:** `factTR 0`, `fibTR 0`, `fibTR 50`, `maxListTR ([] :: [Int])`, `msort ([] :: [Int])`, `msort [42]`, `subsetSum [1,2] 0`, `subsetSum [] 5`, `towersOfHanoi 0 "A" "B" "C"`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> factTR 5
120
> reverseTR "haskell"
"lleksah"
> fibTR 50
12586269025
> maxListTR ([] :: [Int])
Nothing
> maxListTR [3, 9, 2]
Just 9
> msort [5, 2, 9, 1, 5, 6]
[1,2,5,5,6,9]
> towersOfHanoi 3 "A" "B" "C"
[("A","C"),("A","B"),("C","B"),("A","C"),("B","A"),("B","C"),("A","C")]
> subsetSum [3, 34, 4, 12, 5, 2] 9
True
> makeUpper "haskell"
"HaSkElL"
```

Run automated tests (requires Part 1 from Day 04 + today's functions):
```bash
./tests/run_day.sh 04
# Day04: ALL 20 PASSED
```

</details>

<details>
<summary>Solutions</summary>

```haskell
-- Remaining Day04.hs definitions (combine with Part 1 from Day 04):
merge :: Ord a => [a] -> [a] -> [a]
merge [] ys = ys
merge xs [] = xs
merge (x:xs) (y:ys)
  | x <= y    = x : merge xs (y:ys)
  | otherwise = y : merge (x:xs) ys

msort :: Ord a => [a] -> [a]
msort []  = []
msort [x] = [x]
msort xs  = merge (msort left) (msort right)
  where
    (left, right) = splitAt (length xs `div` 2) xs

factTR :: Integer -> Integer
factTR n
  | n < 0     = error "factTR: negative input"
  | otherwise = go n 1
  where
    go 0 acc = acc
    go k acc = go (k - 1) (k * acc)

reverseTR :: [a] -> [a]
reverseTR xs = go xs []
  where
    go []     acc = acc
    go (y:ys) acc = go ys (y : acc)

fibTR :: Int -> Integer
fibTR n
  | n < 0     = error "fibTR: negative input"
  | otherwise = go n 0 1
  where
    go 0 a _ = a
    go k a b = go (k - 1) b (a + b)

maxListTR :: Ord a => [a] -> Maybe a
maxListTR []     = Nothing
maxListTR (x:xs) = Just (go x xs)
  where
    go cur []     = cur
    go cur (y:ys) = go (max cur y) ys

myEven :: Int -> Bool
myEven 0 = True
myEven n
  | n < 0     = myEven (-n)
  | otherwise = myOdd (n - 1)

myOdd :: Int -> Bool
myOdd 0 = False
myOdd n
  | n < 0     = myOdd (-n)
  | otherwise = myEven (n - 1)
```

**Lab 4 & Mutual Recursion Drills:**
```haskell
import Data.Char (toUpper, toLower)

towersOfHanoi :: Int -> String -> String -> String -> [(String, String)]
towersOfHanoi 0 _ _ _ = []
towersOfHanoi n src aux dst =
  towersOfHanoi (n - 1) src dst aux
  ++ [(src, dst)]
  ++ towersOfHanoi (n - 1) aux src dst

subsetSum :: [Int] -> Int -> Bool
subsetSum _  0 = True
subsetSum [] _ = False
subsetSum (x:xs) target = subsetSum xs target || subsetSum xs (target - x)

makeUpper :: String -> String
makeUpper []     = []
makeUpper (c:cs) = toUpper c : makeLower cs

makeLower :: String -> String
makeLower []     = []
makeLower (c:cs) = toLower c : makeUpper cs
```

**Debug Fixes:**
- `msortBad` lacked `msortBad [x] = [x]` (infinite loop on 1-element lists).
- `revSlowTR` both kept original order (didn't reverse!) and used `acc ++ [x]` ($O(n^2)$); replace `acc ++ [x]` with `x : acc`.

</details>
