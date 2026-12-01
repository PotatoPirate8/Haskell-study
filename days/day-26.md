[← Previous: Day 25](day-25.md) | [Index](../README.md) | [Next: Day 27 →](day-27.md)

# Day 26 — Full Timed Mock Exam #1

- **Phase:** 5 — Integration, Timed Mocks & Polishing
- **Syllabus:** Full Weeks 1–10 (Haskell only)
- **Target Time:** 2.5 hours (2 hr strict exam simulation + 30 min post-mortem)

---

## 1. Reading Material

- **No reading before the mock!** Simulate real exam conditions first.
- Afterward, look up only the specific topics you struggled with in [Days 01–24](../README.md).

---

## 2. How It Works — Exam Simulation Rules

1. Open a blank directory/file `Mock1.hs` and GHCi with `:set -Wall`.
2. Close all notes, textbooks, and past code (unless your actual exam is open-book—even then, try closed-book first to expose recall gaps!).
3. Set a **120-minute timer**. Allocate time roughly by marks:
   - Don't get stuck 40 minutes on one bug—write `undefined` or stub types so the rest of the file compiles!
4. After time ends, write a **30-minute Error Log** listing:
   - Which topics took too long?
   - Which GHC errors slowed you down?
   - Which edge cases did you miss?

---

## 3. Practice Questions (2-Hour Full Mock Exam #1)

### Q1 — Comprehensions, `zip` & Tail Recursion (15 mins)
1. Write `rleEncode :: Eq a => [a] -> [(a, Int)]` and `rleDecode :: [(a, Int)] -> [a]` (run-length encoding).
2. Write a tail-recursive `longestStreak :: Eq a => [a] -> Int` (length of longest consecutive identical run).

### Q2 — Folds & Custom Types (15 mins)
1. Write `splitAtPred :: (a -> Bool) -> [a] -> [[a]]` or `initsF :: [a] -> [[a]]` using `foldr` (no explicit recursion).
2. Define `newtype NonEmpty a = NE (a, [a])` and implement `Functor` and `Semigroup` (or `appendNE :: NonEmpty a -> NonEmpty a -> NonEmpty a`).

### Q3 — Trees, `Functor` & Zippers (25 mins)
Given `data Tree a = Empty | Node a (Tree a) (Tree a)`:
1. Implement `foldTree`, `Functor Tree`, and `TreeZipper` (`goLeft`, `goRight`, `goUp`, `topMost`).
2. Write `replaceSubtreeAt :: [Char] -> Tree a -> Tree a -> Maybe (Tree a)` using your zipper.

### Q4 — Graphs & Laziness (20 mins)
1. Given `type Graph a = [(a, [a])]`, write `shortestUnweightedPath :: Eq a => Graph a -> a -> a -> Maybe [a]` using BFS.
2. Write an infinite list `lookAndSay :: [String]` (`"1", "11", "21", "1211", "111221", ...`).

### Q5 — Induction & Lambda Calculus (20 mins, Paper/Comments)
1. Prove by structural induction on `xs`: `length (xs ++ ys) == length xs + length ys`.
2. Reduce $(\lambda x.\, \lambda y.\, x\, (x\, y))\, (\lambda z.\, z\, w)\, y$ to normal form, noting $\alpha$-renaming explicitly.

### Q6 — Interpreters, Parsing & Monads (25 mins)
1. Implement `Parser` (`Functor`, `Applicative`, `Monad`, `Alternative`) and parse balanced brackets `"(())()"` returning nesting depth (`Int`).
2. Given `data Expr = Lit Int | Var String | Lam String Expr | App Expr Expr`, implement a lexical-closure `eval :: Env -> Expr -> Either String Value`.

<details>
<summary>Post-Mock Verification Checks</summary>

```ghci
> rleEncode "aaabbc"
[('a',3),('b',2),('c',1)]
> longestStreak [1,1,2,2,2,3]
3
> initsF [1,2,3]
[[],[1],[1,2],[1,2,3]]
> take 5 lookAndSay
["1","11","21","1211","111221"]
```

</details>
