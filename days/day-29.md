[← Previous: Day 28](day-28.md) | [Index](../README.md) | [Next: Day 30 →](day-30.md)

# Day 29 — Speed Drills & GHC Compiler Error Triage

- **Phase:** 5 — Integration, Timed Mocks & Polishing
- **Syllabus:** Fluency across Weeks 1–10
- **Target Time:** 1.5 hours

---

## 1. Reading Material

- Review the GHCi Cheatsheet in [README.md](../README.md) and your error logs from Days 26 & 28.

---

## 2. How It Works — Fast Compiler Triage

In a computer-aided exam, panicking over a 15-line GHC error wastes huge amounts of time. Learn to read the **top 3 lines** of a GHC error immediately:

| GHC Error Message | Most Likely Cause | 5-Second Fix |
|---|---|---|
| `Couldn't match expected type 'a' with actual type '[a]'` / `Occurs check: cannot construct the infinite type` | Forgot base case `[]`, or passed `x` instead of `[x]`, or applied a function to the wrong number of args | Check `:` vs `++`, or add missing argument |
| `Ambiguous type variable 'a0' arising from a use of 'show' / 'read'` | Calling `read "5"` or `show (read s)` without specifying target type | Add `:: Int` or explicit function signature |
| `Could not deduce (Eq a) arising from a use of '(==)'` | Missing typeclass constraint in signature | Add `Eq a =>` before `->` |
| `parse error on input '='` / `possibly incorrect indentation` | Mixed tabs/spaces, misaligned `where`/`let`/`do` block | Align columns with spaces; check `in` for `let` outside `do` |
| `No instance for (Monad MyType)` or `No instance for (Applicative MyType)` | Forgot `Functor` or `Applicative` superclass instance | Implement `Functor` -> `Applicative` -> `Monad` |
| `Non-exhaustive patterns in function ...` | Missing `[]`, `Empty`, `Nothing`, or fallback `_` case | Turn on `:set -Wall` and handle every constructor |

### Key Tricks for Today's Practice
- **Speed muscle memory (Drills 1–4):** Write all type signatures and `instance` headers *first*, then fill in equations top-to-bottom (`fmap` $\rightarrow$ `pure`/`<*>` $\rightarrow$ `>>=`).
- **Desugaring `let` inside `do` (Drill 5):** `let s = x + y` inside `do` does **not** become `(>>=)`; it stays `let s = x + y in ...` inside the preceding lambda!
- **Reading the *first* line of a GHC error (Drill 6):** Ignore the noise at the bottom—identify whether the mismatch is value vs list (`:` vs `++`), missing type annotation (`read`), missing constraint (`Eq a =>`), or column alignment (`let`/`in`).

---

## 3. Practice Questions (Timed Micro-Drills)

> **Starter File:** [Day29.hs](../practise/Day29.hs) | **Run Tests:** `./tests/run_day.sh 29`

0. **Predict Before Running:** In Drill 6, which *exact* error message category from the table above corresponds to each of `f1`, `f2`, `f3`, and `f4`?
   <details>
   <summary>Prediction Answers</summary>

   - `f1` $\rightarrow$ `Occurs check: cannot construct the infinite type` (`x` vs `[x]`)
   - `f2` $\rightarrow$ `Ambiguous type variable` (`read`)
   - `f3` $\rightarrow$ `Could not deduce (Eq a)`
   - `f4` $\rightarrow$ `parse error` / `possibly incorrect indentation` (if misaligned across lines)

   </details>

Run each drill with a stopwatch—aim to compile cleanly with `:set -Wall`:

1. **Drill 1 (< 3 mins):** Write `newtype Wrap a = Wrap a` + `Functor`, `Applicative`, and `Monad` instances from scratch.
2. **Drill 2 (< 4 mins):** Write `Tree a`, `foldTree`, and `inorder` using `foldTree`.
3. **Drill 3 (< 5 mins):** Write `TreeZipper` (`Crumb`, `goLeft`, `goRight`, `goUp`).
4. **Drill 4 (< 5 mins):** Write `Parser a` + `Functor`/`Applicative`/`Monad`/`Alternative` + `item`/`sat`.
5. **Drill 5 (< 4 mins):** Desugar this `do`-block into `(>>=)` and test both give identical results:
   ```haskell
   pairsCond xs ys = do
     x <- xs
     y <- ys
     let s = x + y
     if even s then return (x, y) else []
   ```
6. **Drill 6 (Error-Fix Sprint, < 6 mins):** Paste these broken snippets into `Triage.hs`, read the GHC error, and fix each in under 1 minute:
   ```haskell
   f1 x xs = x ++ xs
   f2 s = show (read s)
   f3 xs = [x | x <- xs, x == head xs]   -- signature: f3 :: [a] -> [a]
   f4 x = let y = x + 1 in
     y * 2
   ```

- **Edge Cases to Test:** Empty lists in `pairsCond' [] [1..3]`, `Empty` tree in `inorder`, `goUp` at root in `TreeZipper`, and `parse (sat (== 'a')) ""` returning `[]`.

<details>
<summary>Drill 6 Diagnosis</summary>

- `f1`: `x` is element, `xs` is list; use `x : xs` (or `[x] ++ xs`).
- `f2`: `read s` has ambiguous type; annotate `(read s :: Int)` or give `f2 :: String -> String` with explicit `read @Int s`.
- `f3`: Needs `Eq a => [a] -> [a]`.
- `f4`: Check indentation if tabs/spaces are mixed or `let`/`in` is inside a `do` block vs pure expression.

</details>

<details>
<summary>Solutions (Drills 1–6)</summary>

1. **Drill 1 (`Wrap` FAM Instances):**
   ```haskell
   newtype Wrap a = Wrap a deriving (Show, Eq)
   instance Functor Wrap where
     fmap f (Wrap x) = Wrap (f x)
   instance Applicative Wrap where
     pure = Wrap
     Wrap f <*> Wrap x = Wrap (f x)
   instance Monad Wrap where
     Wrap x >>= f = f x
   ```
2. **Drill 2 (`Tree` & `foldTree`):**
   ```haskell
   data Tree a = Empty | Node a (Tree a) (Tree a) deriving (Show, Eq)

   foldTree :: (a -> b -> b -> b) -> b -> Tree a -> b
   foldTree _ v Empty        = v
   foldTree f v (Node x l r) = f x (foldTree f v l) (foldTree f v r)

   inorder :: Tree a -> [a]
   inorder = foldTree (\x l r -> l ++ [x] ++ r) []
   ```
3. **Drill 3 (`TreeZipper`):**
   See `Crumb`, `goLeft`, `goRight`, `goUp` in [Day 10](day-10.md).
4. **Drill 4 (`Parser` Core):**
   See `Parser`, `Functor`, `Applicative`, `Monad`, `Alternative`, `item`, `sat` in [Day 22](day-22.md).
5. **Drill 5 (Desugaring `pairsCond`):**
   ```haskell
   pairsCond' :: Integral a => [a] -> [a] -> [(a, a)]
   pairsCond' xs ys =
     xs >>= \x ->
     ys >>= \y ->
     let s = x + y
     in if even s then return (x, y) else []
   ```
6. **Drill 6 (Fixed Snippets):**
   ```haskell
   f1 :: a -> [a] -> [a]
   f1 x xs = x : xs

   f2 :: String -> String
   f2 s = show (read s :: Int)

   f3 :: Eq a => [a] -> [a]
   f3 xs = [x | x <- xs, x == head xs]

   f4 :: Int -> Int
   f4 x = let y = x + 1 in y * 2
   ```

**Alternative Solution (Drill 2 `inorder` via Direct Structural Recursion, without `foldTree`):**
```haskell
inorderRec :: Tree a -> [a]
inorderRec Empty        = []
inorderRec (Node x l r) = inorderRec l ++ [x] ++ inorderRec r
```

</details>
