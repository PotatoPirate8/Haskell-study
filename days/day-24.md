[← Previous: Day 23](day-23.md) | [Index](../README.md) | [Next: Day 25 →](day-25.md)

# Day 24 — Checkpoint 3: Assessment 3 Timed Drill (Weeks 8–10)

- **Phase:** 4 — Interpreters, I/O, Parsing, Applicatives & Monads
- **Syllabus:** Review of Weeks 8–10 (Assessment 3 scope, Haskell only)
- **Target Time:** 90 minutes (60 min timed coding + 30 min review)

---

## 1. Reading Material

- Review [Day 18](day-18.md) through [Day 23](day-23.md) and Labs 15–20.

---

## 2. How It Works — Checkpoint Protocol

Assessment 3 tests the hardest coding abstractions in the course: **interpreters/closures, parsers, applicatives, and monads**:
1. Create `Checkpoint3.hs`, enable `:set -Wall`, close all notes.
2. Complete all 4 tasks in **60 minutes**.
3. Use the remaining 30 minutes to test edge cases and repair any `Functor`/`Applicative`/`Monad` boilerplate hesitations.

---

## 3. Practice Questions (60-Minute Timed Set)

### Task 1 — Closure Interpreter Extension (15 mins)
Using `Expr` (`Lit`, `Var`, `Add`, `Lam`, `App`, `Let`) and `Value` (`VInt`, `VClos Name Expr Env`):
- Implement `eval :: Env -> Expr -> Either String Value` from scratch.
- Add `Pair Expr Expr`, `Fst Expr`, and `Snd Expr` with `VPair Value Value`.

### Task 2 — CPS / Continuations (10 mins)
Write `treeSumCPS :: Tree Int -> (Int -> r) -> r` (for `data Tree a = Empty | Node a (Tree a) (Tree a)`) without returning integers directly until the final continuation is invoked.

### Task 3 — Monadic Parser (20 mins)
Write `Parser a` with `Functor`, `Applicative`, `Monad`, `Alternative`, `item`, `sat`, `char`, `nat`, `token`, and parse a list of commands separated by `;` (e.g., `"add 3; mul 2; add 5"`) into a `[Cmd]` AST!

### Task 4 — Custom Monad (`State` or `Result`) (15 mins)
Define `newtype StackM a = StackM ([Int] -> Either String (a, [Int]))` (combining `State [Int]` + `Either String`!).
1. Implement `Functor`, `Applicative`, and `Monad` for `StackM`.
2. Implement `push :: Int -> StackM ()`, `pop :: StackM Int` (failing with `Left "empty stack"` on `[]`), and `addTop :: StackM ()` using `do`-notation.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> runStack (push 3 >> push 4 >> addTop >> pop) []
Right (7,[])
> runStack pop []
Left "empty stack"
> eval [] (Fst (Pair (Add (Lit 2) (Lit 3)) (Lit 9)))
Right (VInt 5)
```

</details>
