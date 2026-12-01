[← Previous: Day 27](day-27.md) | [Index](../README.md) | [Next: Day 29 →](day-29.md)

# Day 28 — Full Timed Mock Exam #2

- **Phase:** 5 — Integration, Timed Mocks & Polishing
- **Syllabus:** Full Weeks 1–10 (Haskell only)
- **Target Time:** 2.5 hours (2 hr strict simulation + 30 min review)

---

## 1. Reading Material

- **No reading before starting.** Keep only GHC/GHCi open with `:set -Wall`.
- After finishing, compare your speed and accuracy against Mock Exam #1 ([Day 26](day-26.md)).

---

## 2. How It Works — Exam Simulation Rules

Focus today on **clean first-compile habits** and **time discipline**:
- Write explicit type signatures for *every* top-level function before implementing its body—this gives GHC exact information for crisp error messages.
- If a question asks for a specific typeclass (`Functor`, `Applicative`, `Monad`), write the minimal skeleton first (`fmap = undefined`, etc.) so the module loads while you fill pieces in.

---

## 3. Practice Questions (2-Hour Full Mock Exam #2)

### Q1 — Functions, Comprehensions & Recursion (15 mins)
1. Write `caesar :: Int -> String -> String` shifting lowercase letters `'a'..'z'` cleanly (wrap around with `mod 26`).
2. Write `mergeUnique :: Ord a => [a] -> [a] -> [a]` merging two sorted lists while removing duplicates.

### Q2 — Higher-Order Functions & ASTs (20 mins)
Given `data BExpr = BVal Bool | BVar String | Not BExpr | And BExpr BExpr | Or BExpr BExpr`:
1. Write `foldBExpr` (5 function arguments, one per constructor).
2. Using `foldBExpr`, implement `varsB :: BExpr -> [String]` and `evalB :: [(String, Bool)] -> BExpr -> Maybe Bool`.

### Q3 — Typeclasses & Inductive Graphs (25 mins)
1. Define `class Invertible a where invert :: a -> a` and give instances for `Bool`, `(a, b)` (requires `Invertible a, Invertible b`), and `Tree a` (mirroring the tree and inverting node values).
2. Given `type AdjGraph a = [(a, [a])]` (or your `Gr` inductive graph), write `connectedComponents :: Eq a => AdjGraph a -> [[a]]` for an undirected graph.

### Q4 — Evaluation Order, Laziness & Lambda Calculus (20 mins)
1. Define an infinite list `collatz :: Integer -> [Integer]` and use it to find the starting number in `[1..100]` with the longest sequence before hitting `1`.
2. Show CBV vs CBN steps for `(\x -> if x == 0 then 1 else x * 2) (3 - 3)`.
3. Determine whether $(\lambda x.\, x\, (\lambda y.\, y))\, (\lambda z.\, z\, a)$ has a normal form; if so, compute it.

### Q5 — Monads, `State`, and Parsing (40 mins)
1. Implement `Parser` and parse simple `key=val` pairs separated by commas (`"x=10, y=20"`) into `[(String, Int)]`.
2. Implement `State s a` (`Functor`, `Applicative`, `Monad`) and write `numberLines :: [String] -> [(Int, String)]` using `State Int` (or `zip` vs `State`—implement with `State` specifically to practice threading state).

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> mergeUnique [1,2,4,5] [2,3,5,6]
[1,2,3,4,5,6]
> take 8 (collatz 6)
[6,3,10,5,16,8,4,2]
> parse kvList "x=10, y=20"
[([("x",10),("y",20)],"")]
```

</details>
