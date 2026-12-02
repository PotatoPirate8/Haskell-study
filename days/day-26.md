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

### Key Tricks for Today's Practice
- **Q1 (`longestStreak`):** Track `(prev, best, curr)` in a strict accumulator loop—reset `curr = 1` and update `best = max best curr` whenever `y /= prev`, and remember `max best curr` on `[]`.
- **Q2 (`initsF` via `foldr`):** At each element `x`, prepend `[]` to the front and `map (x :)` across all existing suffixes `acc` (`foldr (\x acc -> [] : map (x :) acc) [[]]`).
- **Q3 (`replaceSubtreeAt`):** Walk the path `'L'`/`'R'` to reach `(oldSubtree, bs)`, swap the focus to `(newT, bs)`, and call `fst . topMost`.
- **Q4 (`shortestUnweightedPath` & `lookAndSay`):** Queue full paths `[u : path]` in BFS (the first time `target` is dequeued is guaranteed shortest!), and build `lookAndSay` lazily via `iterate` over RLE.
- **Q6 (`parensDepth`):** Parse `many oneGroup` where `oneGroup = char '(' *> parensDepth <* char ')'` adds `1 + d`, then take `maximum . (0 :)` so empty `""` has depth `0`!

---

## 3. Practice Questions (2-Hour Full Mock Exam #1)

> **Starter File:** [Day26.hs](../practise/Day26.hs) | **Run Tests:** `./tests/run_day.sh 26` | **Log Score:** [ERROR_LOG.md](../ERROR_LOG.md)
>
> **Suggested Scoring Rubric (100 Marks):** Q1 (12) + Q2 (12) + Q3 (20) + Q4 (18) + Q5 (18) + Q6 (20).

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

- **Edge Cases to Test:** Empty input in `longestStreak [] == 0`, `rleEncode [] == []`, `parensDepth "" == [(0, "")]`, unreachable BFS target returning `Nothing`, and lexical shadowing in `eval`.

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

<details>
<summary>Solutions</summary>

### Q1 — Comprehensions, `zip` & Tail Recursion
```haskell
{-# LANGUAGE BangPatterns #-}

rleEncode :: Eq a => [a] -> [(a, Int)]
rleEncode []     = []
rleEncode (x:xs) = (x, 1 + length ys) : rleEncode zs
  where (ys, zs) = span (== x) xs

rleDecode :: [(a, Int)] -> [a]
rleDecode = concatMap (\(x, n) -> replicate n x)

longestStreak :: Eq a => [a] -> Int
longestStreak []     = 0
longestStreak (x:xs) = go x 1 1 xs
  where
    go _ !best !curr [] = max best curr
    go prev !best !curr (y:ys)
      | y == prev = go prev best (curr + 1) ys
      | otherwise = go y (max best curr) 1 ys
```

### Q2 — Folds & Custom Types
```haskell
initsF :: [a] -> [[a]]
initsF = foldr (\x acc -> [] : map (x :) acc) [[]]

newtype NonEmpty a = NE (a, [a]) deriving (Show, Eq)

instance Functor NonEmpty where
  fmap f (NE (x, xs)) = NE (f x, map f xs)

instance Semigroup (NonEmpty a) where
  NE (x, xs) <> NE (y, ys) = NE (x, xs ++ y : ys)
```

### Q3 — Trees, `Functor` & Zippers
```haskell
data Tree a = Empty | Node a (Tree a) (Tree a) deriving (Show, Eq)

foldTree :: (a -> b -> b -> b) -> b -> Tree a -> b
foldTree _ v Empty        = v
foldTree f v (Node x l r) = f x (foldTree f v l) (foldTree f v r)

instance Functor Tree where
  fmap _ Empty        = Empty
  fmap f (Node x l r) = Node (f x) (fmap f l) (fmap f r)

-- (Using Crumb, Zipper, goLeft, goRight, goUp, topMost from Day 10)
replaceSubtreeAt :: [Char] -> Tree a -> Tree a -> Maybe (Tree a)
replaceSubtreeAt path newT tree =
  fst . topMost . (\(_, bs) -> (newT, bs)) <$> walk path (tree, [])
  where
    walk []       z = Just z
    walk ('L':ds) z = goLeft z >>= walk ds
    walk ('R':ds) z = goRight z >>= walk ds
    walk _        _ = Nothing
```

### Q4 — Graphs & Laziness
```haskell
type Graph a = [(a, [a])]

shortestUnweightedPath :: Eq a => Graph a -> a -> a -> Maybe [a]
shortestUnweightedPath g start target = bfs [] [[start]]
  where
    neighbors v = maybe [] id (lookup v g)
    bfs _ [] = Nothing
    bfs visited (path:q)
      | curr == target      = Just (reverse path)
      | curr `elem` visited = bfs visited q
      | otherwise =
          let nexts = [u : path | u <- neighbors curr, u `notElem` visited]
          in bfs (curr : visited) (q ++ nexts)
      where curr = head path

lookAndSay :: [String]
lookAndSay = iterate nextRow "1"
  where nextRow s = concatMap (\(c, n) -> show n ++ [c]) (rleEncode s)
```

### Q5 — Induction & Lambda Calculus
1. **Prove `length (xs ++ ys) == length xs + length ys`** (induction on `xs`):
   - *Base (`xs = []`):* `length ([] ++ ys) = length ys = 0 + length ys = length [] + length ys` ✓
   - *Inductive (`xs = x:xs'`):* Assume `length (xs' ++ ys) == length xs' + length ys`.
     ```text
       length ((x:xs') ++ ys)
     = length (x : (xs' ++ ys))
     = 1 + length (xs' ++ ys)
     = 1 + (length xs' + length ys)   -- IH
     = (1 + length xs') + length ys
     = length (x:xs') + length ys
     ```
2. **Lambda Reduction:**
   $(\lambda x.\, \lambda y.\, x\, (x\, y))\, (\lambda z.\, z\, w)\, y$
   - Note $y$ is the outer argument and $w \neq y$ (no variable capture on substituting $x := (\lambda z.\, z\, w)$):
   - $\to_\beta (\lambda y.\, (\lambda z.\, z\, w)\, ((\lambda z.\, z\, w)\, y))\, y$
   - $\to_\beta (\lambda z.\, z\, w)\, ((\lambda z.\, z\, w)\, y)$
   - $\to_\beta ((\lambda z.\, z\, w)\, y)\, w$
   - $\to_\beta (y\, w)\, w \equiv y\, w\, w$

### Q6 — Interpreters, Parsing & Monads
*(Using `Parser` from Day 22 and `eval` from Day 19.)*
```haskell
parensDepth :: Parser Int
parensDepth = maximum . (0 :) <$> many oneGroup
  where
    oneGroup = do
      _ <- char '('
      d <- parensDepth
      _ <- char ')'
      return (1 + d)
```
For `eval`:
```haskell
type Env = [(String, Value)]
data Expr = ELit Int | EVar String | ELam String Expr | EApp Expr Expr deriving (Show, Eq)
data Value = VInt Int | VClos String Expr Env deriving (Show, Eq)

eval :: Env -> Expr -> Either String Value
eval _   (ELit n)      = Right (VInt n)
eval env (EVar x)      = maybe (Left ("Unbound: " ++ x)) Right (lookup x env)
eval env (ELam x body) = Right (VClos x body env)
eval env (EApp f arg)  = do
  vf <- eval env f
  va <- eval env arg
  case vf of
    VClos x body closEnv -> eval ((x, va) : closEnv) body
    _                    -> Left "Cannot apply non-function"
```

**Alternative Solutions (Direct Recursion, without `span`/`concatMap`/`replicate`/`foldr`/`iterate`):**
```haskell
{-# LANGUAGE BangPatterns #-}

rleEncodeRec :: Eq a => [a] -> [(a, Int)]
rleEncodeRec []     = []
rleEncodeRec (x:xs) = countRun x 1 xs
  where
    countRun cur !n [] = [(cur, n)]
    countRun cur !n (y:ys)
      | y == cur  = countRun cur (n + 1) ys
      | otherwise = (cur, n) : rleEncodeRec (y:ys)

rleDecodeRec :: [(a, Int)] -> [a]
rleDecodeRec [] = []
rleDecodeRec ((x, n):ps)
  | n <= 0    = rleDecodeRec ps
  | otherwise = x : rleDecodeRec ((x, n - 1) : ps)

initsRec :: [a] -> [[a]]
initsRec []     = [[]]
initsRec (x:xs) = [] : prependAll x (initsRec xs)
  where
    prependAll _ []       = []
    prependAll y (ys:yss) = (y : ys) : prependAll y yss

lookAndSayRec :: [String]
lookAndSayRec = build "1"
  where
    build s = s : build (say (rleEncodeRec s))
    say []          = []
    say ((c, n):ps) = show n ++ [c] ++ say ps
```

</details>
