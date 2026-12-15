[← Day 17](day-17.md) | [Index](../README.md) | [Day 19 →](day-19.md)

# Day 18 — Evaluation Strategies (CBV/CBN), Laziness, Streams & `($!)`

- **Phase:** 4 — Proofs, Laziness, Lambda Calculus, CEK Machine, I/O & Monoids
- **Syllabus:** Week 11 (`Haskell_Lecture_28.pdf`, `Haskell_Lecture_29.pdf`)
- **Slides & PDFs:** [Haskell_Lecture_28.pdf](../slides/Week%2011%20Lectures/Haskell_Lecture_28.pdf), [Haskell_Lecture_29.pdf](../slides/Week%2011%20Lectures/Haskell_Lecture_29.pdf)
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) (§9.1)
- **Target Time:** 2 hours

---

## 1. Reading Material

- **Course Notes:** [Haskell_Lecture_28.pdf](../slides/Week%2011%20Lectures/Haskell_Lecture_28.pdf) (*Evaluation, Reduction & Lambda Expressions*) and [Haskell_Lecture_29.pdf](../slides/Week%2011%20Lectures/Haskell_Lecture_29.pdf) (*Call-by-Value, Call-by-Name, Laziness & Strictness*).
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md §9.1](../SYNTAX_AND_TECHNIQUES.md#91-redexes-cbv-cbn--lazy-evaluation-w11-l28l29).
- **Supplementary Reading (Optional):**
  - *Programming in Haskell* (Hutton, 2nd ed.): Ch. 15 (*Lazy Evaluation*).

---

## 2. How It Works

### Redexes & No Reduction Under $\lambda$
- **Redex** (*reducible expression*): a function applied to an argument expression.
  - **Innermost redex:** contains **no** other redex inside it.
  - **Outermost redex:** is **not** contained inside any other redex.
  - **Leftmost / Rightmost:** breaks ties when multiple innermost or outermost redexes exist (e.g., `(1 + 2) * (3 + 4)` has two innermost redexes).
- **No reduction under $\lambda$:** Redexes inside a lambda body (`\x -> 1 + 2` or `\x -> add 5 x`) are **not** reduced until the lambda is applied. A $\lambda$-abstraction is already a **terminated (suspended / thunked) value**.

### Call-by-Value (CBV) vs Call-by-Name (CBN) vs Lazy Evaluation
| Strategy | Redex Selection | Termination (`fst (0, inf)`) | Sharing |
|---|---|---|---|
| **CBV** (C, Java, Python, OCaml) | Leftmost **innermost** (no reduction under $\lambda$) | **Diverges** (evaluates `inf` before calling `fst`) | Argument evaluated once before call |
| **CBN** | Leftmost **outermost** (no reduction under $\lambda$) | **Terminates** (`0`) | **Recomputes** duplicated args (e.g. `replicate 10 (pi^2)`) |
| **Lazy Evaluation** (Haskell) | **CBN + Graph Reduction** | **Terminates** (`0`) | Substitutes **shared pointers**; each thunk evaluated **at most once** |

### Infinite Lists & Modularity
Because Haskell is lazy, producers and consumers decouple cleanly:
```haskell
ones :: [Int]
ones = 1 : ones

-- Sieve of Eratosthenes:
sieve :: [Int] -> [Int]
sieve (p:xs) = p : sieve [x | x <- xs, x `mod` p /= 0]
sieve []     = []

primes :: [Int]
primes = sieve [2..]
```
Consume infinite lists with `head`, `take`, or `takeWhile` (never `filter (< 100) primes`, which searches forever after passing `100`!).

### Thunk Space Leaks & Strict Application `($!)`
In lazy tail recursion:
```haskell
sumLazy :: Int -> [Int] -> Int
sumLazy acc []     = acc
sumLazy acc (x:xs) = sumLazy (acc + x) xs
```
`sumLazy 0 [1,2,3]` does **not** add eagerly—it builds a huge thunk chain `((0 + 1) + 2) + 3` on the heap!
**Strict application `($!)`** forces **WHNF** (Weak Head Normal Form—top-level constructor/number evaluation) of its RHS before calling the function:
- `(f $! x) y` forces `x`
- `(f x) $! y` forces `y`
- `(f $! x) $! y` forces both `x` and `y`

```haskell
sumStrict :: Int -> [Int] -> Int
sumStrict acc []     = acc
sumStrict acc (x:xs) = (sumStrict $! (acc + x)) xs
```

### Inspecting Thunks in GHCi with `:sprint`
`:sprint expr` prints what has been evaluated so far without forcing thunks (`_` denotes an unevaluated thunk):
```ghci
> let xs = map (*2) [1,2,3 :: Int]
> :sprint xs
xs = _
> head xs
2
> :sprint xs
xs = 2 : _
```

### Key Tricks & Pitfalls
- **Evaluating an infinite list directly in GHCi:** Typing `ones` or `primes` in GHCi invokes `show` across every element and hangs until `Ctrl + C`. Always wrap in `take n`.
- **`($!)` forces only WHNF, not deep elements:** `(id $! [1 + 2, 3 + 4])` only forces the outer `(:)` constructor (`(1 + 2) : _`), not `1 + 2` inside the list!
- **Two-argument strict call parentheses:** Write `(sumStrict $! (acc + x)) xs`, **not** `sumStrict $! (acc + x) xs` (which tries to apply `(acc + x)` as a function to `xs`!).
- **Monotonic infinite streams (`takeWhile` vs `filter`):** `takeWhile (< 10000) primes` terminates; `filter (< 10000) primes` loops forever.

---

## 3. Practice Questions

> **Starter File:** [Day15.hs](../practise/Day15.hs) | **Run Tests:** `./tests/run_day.sh 15` (**Direct Match**)

0. **Predict Before Running:** Without opening GHCi, predict:
   - Given `inf = 1 + inf` and `square x = x * x`, trace `square (1 + 2)` under **CBV** vs **CBN** vs **Lazy (Graph Reduction)** (how many times is `1 + 2` evaluated in each?).
   - In `let xs = [1..5 :: Int]` followed by `xs !! 2`, what does `:sprint xs` show if `xs` is polymorphic vs monomorphic `:: [Int]`?
   - What happens if you evaluate `head ((\x -> 1 : inf) (error "boom"))` in Haskell?
   <details>
   <summary>Prediction Answers</summary>

   - **CBV:** `square (1 + 2)` $\to$ `square 3` $\to$ `3 * 3` $\to$ `9` (`1 + 2` evaluated **once**). **CBN:** `square (1 + 2)` $\to$ `(1 + 2) * (1 + 2)` $\to$ `3 * (1 + 2)` $\to$ `3 * 3` $\to$ `9` (`1 + 2` evaluated **twice**). **Lazy:** `square (1 + 2)` $\to$ `p * p` where `p = 1 + 2`, forced once to `3`, shared $\to$ `3 * 3` $\to$ `9` (evaluated **once**).
   - Polymorphic values (`Num a => [a]`) hide a dictionary argument and often stay `_` in `:sprint`; with explicit `:: [Int]`, `xs !! 2` forces spine cells up to index 2 (`_ : _ : _ : _`), leaving elements unevaluated (`_ : _ : 3 : _` if index 2 wasn't printed? Wait: `xs !! 2` returns `3` and GHCi prints `3`, so `xs = _ : _ : 3 : _`!).
   - Returns `1`: the lambda ignores `x` (`error "boom"` is never forced) and `head` only forces the first cons cell `1 : _`, never touching `inf`.

   </details>

1. **Infinite Streams & Infinite Trees (`Day15.hs`):** Implement:
   - `iterate' :: (a -> a) -> a -> [a]`
   - `sqroot :: Double -> Double` (Heron/Newton iteration $x_{k+1} = (x_k + n / x_k)/2$ starting at `1.0`, stopping when consecutive approximations differ by $< 10^{-12}$)
   - `infTree :: Tree (Int, Int)` (root `(0, 0)`, left child increments first coordinate `(l + 1, r)`, right child increments second `(l, r + 1)`)
   - `cutTree :: Int -> Tree a -> Tree a` (cuts depth at `n`: `cutTree 0 _ = Empty`).
2. **Hand-Trace CBV vs CBN (Written Drill):** Let `f x y = if x == 0 then 0 else y` and `loop = 1 + loop`. Write out the step-by-step reduction of `f (2 - 2) loop` under **CBV** and **CBN**.
3. **`:sprint` & `($!)` Lab (GHCi Drill):** Define `sumLazy` and `sumStrict` using `($!)`, run `:set +s` in GHCi on `[1..1000000 :: Int]`, and inspect `let ys = map (+1) [1,2,3 :: Int]` with `:sprint ys` before and after `length ys` vs `ys !! 1`.
4. **Debug the Broken Code:** Fix the two bugs below (`($!)` precedence bug + infinite `filter` bug):
   ```haskell
   sumBad :: Int -> [Int] -> Int
   sumBad acc []     = acc
   sumBad acc (x:xs) = sumBad $! (acc + x) xs

   primesUnder100 :: [Int]
   primesUnder100 = filter (< 100) primes
   ```
- **Edge Cases to Test:** `cutTree 0 infTree` and `cutTree (-1) infTree` (`Empty`); `sqroot 9` and `sqroot 2`; `take 0 ones`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> :l practise/Day15.hs
> take 10 fibs
[0,1,1,2,3,5,8,13,21,34]
> take 8 primes
[2,3,5,7,11,13,17,19]
> take 5 (iterate' (*2) (1 :: Int))
[1,2,4,8,16]
> abs (sqroot 2 - sqrt 2) < 1e-8
True
> cutTree 2 infTree
Node (0,0) (Node (1,0) Empty Empty) (Node (0,1) Empty Empty)
```

</details>

<details>
<summary>Solutions</summary>

1. **`Day15.hs`:**
   ```haskell
   iterate' :: (a -> a) -> a -> [a]
   iterate' f x = x : iterate' f (f x)

   sqroot :: Double -> Double
   sqroot n = converge (iterate' next 1.0)
     where
       next x = (x + n / x) / 2
       converge (x:y:ys)
         | abs (x - y) < 1e-12 = y
         | otherwise           = converge (y:ys)
       converge [x] = x
       converge []  = 0

   infTree :: Tree (Int, Int)
   infTree = build (0, 0)
     where
       build (l, r) = Node (l, r) (build (l + 1, r)) (build (l, r + 1))

   cutTree :: Int -> Tree a -> Tree a
   cutTree n _ | n <= 0 = Empty
   cutTree _ Empty      = Empty
   cutTree n (Node x l r) = Node x (cutTree (n - 1) l) (cutTree (n - 1) r)
   ```
2. **CBV vs CBN Trace (`f (2 - 2) loop`):**
   - **CBV** (leftmost innermost): `f (2 - 2) loop` $\to$ `f 0 loop` $\to$ `f 0 (1 + loop)` $\to$ `f 0 (1 + (1 + loop))` $\to \dots$ (**diverges**).
   - **CBN** (leftmost outermost): `f (2 - 2) loop` $\to$ `if (2 - 2) == 0 then 0 else loop` $\to$ `if 0 == 0 then 0 else loop` $\to$ `if True then 0 else loop` $\to$ `0` (**terminates**).
3. **`sumStrict` & `:sprint`:**
   ```haskell
   sumStrict :: Int -> [Int] -> Int
   sumStrict acc []     = acc
   sumStrict acc (x:xs) = (sumStrict $! (acc + x)) xs
   ```
   In GHCi: `length ys` forces only the list spine (`[_ , _ , _]`), whereas `ys !! 1` prints `3` so `:sprint ys` shows `ys = [_ , 3, _]`.
4. **Debug Fixes:**
   ```haskell
   sumFixed :: Int -> [Int] -> Int
   sumFixed acc []     = acc
   sumFixed acc (x:xs) = (sumFixed $! (acc + x)) xs

   primesUnder100Fixed :: [Int]
   primesUnder100Fixed = takeWhile (< 100) primes
   ```

</details>
