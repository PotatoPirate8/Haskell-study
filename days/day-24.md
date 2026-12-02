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

### Key Tricks for Today's Practice
- **Task 1 (`Pair`/`Fst`/`Snd`):** `Pair e1 e2` evaluates both components with `<$>`/`<*>` into `VPair`; `Fst` and `Snd` pattern-match `VPair a b` and return a clear `Left` error on non-pairs.
- **Task 2 (`treeSumCPS`):** Accumulate the left subtree first inside a lambda continuation (`treeSumCPS l (\sl -> ...)`), then the right subtree (`treeSumCPS r (\sr -> k (x + sl + sr))`).
- **Task 3 (`Cmd` parser):** Parse one command (`add` or `mul` + `token int`) and combine with `sepBy pCmd (symbol ";")`.
- **Task 4 (`StackM` = `State` + `Either`):** Inside `(<*>)` and `(>>=)`, use `Either`'s `do`-notation on `(s -> Either String (a, [Int]))` so errors propagate automatically while threading the updated stack `[Int]` forward!

---

## 3. Practice Questions (60-Minute Timed Set)

> **Starter File:** [Day24.hs](../practise/Day24.hs) | **Run Tests:** `./tests/run_day.sh 24` | **Log Score:** [ERROR_LOG.md](../ERROR_LOG.md)
>
> **Suggested Scoring Rubric (100 Marks):** Task 1 (25) + Task 2 (20) + Task 3 (30) + Task 4 (25).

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

- **Edge Cases to Test:** `Fst`/`Snd` applied to non-pair `Lit 1`, `addTop` with `< 2` items on stack, `pop` on `[]`, and `pCmds ""` returning `[([], "")]`.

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

<details>
<summary>Solutions</summary>

1. **Task 1 — Closure Interpreter Extension:**
   ```haskell
   type Name = String
   type Env  = [(Name, Value)]

   data Expr
     = Lit Int | Var Name | Add Expr Expr
     | Lam Name Expr | App Expr Expr | Let Name Expr Expr
     | Pair Expr Expr | Fst Expr | Snd Expr
     deriving (Show, Eq)

   data Value
     = VInt Int | VClos Name Expr Env | VPair Value Value
     deriving (Show, Eq)

   eval :: Env -> Expr -> Either String Value
   eval _   (Lit n) = Right (VInt n)
   eval env (Var x) = maybe (Left ("Unbound: " ++ x)) Right (lookup x env)
   eval env (Add a b) = do
     va <- eval env a
     vb <- eval env b
     case (va, vb) of
       (VInt x, VInt y) -> Right (VInt (x + y))
       _                -> Left "Type error in Add"
   eval env (Lam x body) = Right (VClos x body env)
   eval env (Let x e1 e2) = do
     v1 <- eval env e1
     eval ((x, v1) : env) e2
   eval env (App f arg) = do
     vf <- eval env f
     va <- eval env arg
     case vf of
       VClos x body closEnv -> eval ((x, va) : closEnv) body
       _                    -> Left "Cannot apply non-function"
   eval env (Pair a b) = VPair <$> eval env a <*> eval env b
   eval env (Fst p) = do
     vp <- eval env p
     case vp of
       VPair a _ -> Right a
       _         -> Left "Fst expects Pair"
   eval env (Snd p) = do
     vp <- eval env p
     case vp of
       VPair _ b -> Right b
       _         -> Left "Snd expects Pair"
   ```
2. **Task 2 — CPS / Continuations:**
   ```haskell
   data Tree a = Empty | Node a (Tree a) (Tree a) deriving (Show, Eq)

   treeSumCPS :: Tree Int -> (Int -> r) -> r
   treeSumCPS Empty        k = k 0
   treeSumCPS (Node x l r) k =
     treeSumCPS l (\sl -> treeSumCPS r (\sr -> k (x + sl + sr)))
   ```
3. **Task 3 — Monadic Parser (`[Cmd]`):**
   *(Using `Parser`, `sat`, `char`, `string`, `int`, `token`, `symbol`, `sepBy` from Day 22.)*
   ```haskell
   data Cmd = AddCmd Int | MulCmd Int deriving (Show, Eq)

   pCmd :: Parser Cmd
   pCmd = (symbol "add" *> (AddCmd <$> token int))
      <|> (symbol "mul" *> (MulCmd <$> token int))

   pCmds :: Parser [Cmd]
   pCmds = sepBy pCmd (symbol ";")
   ```
4. **Task 4 — Custom Monad (`StackM`):**
   ```haskell
   newtype StackM a = StackM ([Int] -> Either String (a, [Int]))

   runStack :: StackM a -> [Int] -> Either String (a, [Int])
   runStack (StackM f) s = f s

   instance Functor StackM where
     fmap g (StackM f) = StackM (\s -> (\(a, s') -> (g a, s')) <$> f s)

   instance Applicative StackM where
     pure x = StackM (\s -> Right (x, s))
     StackM fg <*> StackM fx = StackM (\s -> do
       (g, s1) <- fg s
       (x, s2) <- fx s1
       Right (g x, s2))

   instance Monad StackM where
     StackM fx >>= k = StackM (\s -> do
       (a, s1) <- fx s
       runStack (k a) s1)

   push :: Int -> StackM ()
   push x = StackM (\s -> Right ((), x : s))

   pop :: StackM Int
   pop = StackM (\s -> case s of
     []     -> Left "empty stack"
     (x:xs) -> Right (x, xs))

   addTop :: StackM ()
   addTop = do
     a <- pop
     b <- pop
     push (a + b)
   ```

**Alternative Solutions (Explicit Recursive Parser & Direct `StackM` State Pattern Matching, without `sepBy`/`do`):**
```haskell
pCmdsRec :: Parser [Cmd]
pCmdsRec = (do x <- pCmd; xs <- rest; return (x : xs)) <|> return []
  where
    rest = (do _ <- symbol ";"; x <- pCmd; xs <- rest; return (x : xs)) <|> return []

addTopRec :: StackM ()
addTopRec = StackM (\s -> case s of
  (a:b:rest) -> Right ((), (a + b) : rest)
  _          -> Left "empty stack")
```

</details>
