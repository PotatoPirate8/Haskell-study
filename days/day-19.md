[← Previous: Day 18](day-18.md) | [Index](../README.md) | [Next: Day 20 →](day-20.md)

# Day 19 — Environments, Closures & Continuations

- **Phase:** 4 — Interpreters, I/O, Parsing, Applicatives & Monads
- **Syllabus:** Week 8 (Lectures 22–24, Lab 15–16)
- **Topics:** Environments, Continuations, Closures
- **Target Time:** 2 hours

---

## 1. Reading Material

- **Course Notes:** Week 8 Lectures 22–24 (Environments, Continuations, Closures) & Lab 15–16 (*Interpreters*).

---

## 2. How It Works

### Why Environments & Closures Instead of Substitution?
Substitution copies ASTs and risks variable capture. Real interpreters pass an **environment** `Env` mapping variable names to evaluated values.

Wait—what happens when a function is returned from an inner scope?
```haskell
let x = 10 in (\y -> x + y)
```
When `(\y -> x + y)` is called later in a scope where `x = 99` (or `x` isn't defined), it must remember `x = 10` from **where it was defined** (lexical scoping), not where it is called (dynamic scoping).
A **closure** packages `(parameter, body, definingEnvironment)` together:

```haskell
type Name = String
type Env  = [(Name, Value)]

data Expr
  = Lit Int
  | Var Name
  | Add Expr Expr
  | Lam Name Expr
  | App Expr Expr
  | Let Name Expr Expr
  deriving (Show, Eq)

data Value
  = VInt Int
  | VClos Name Expr Env
  deriving (Show, Eq)

eval :: Env -> Expr -> Either String Value
eval _   (Lit n)   = Right (VInt n)
eval env (Var x)   = maybe (Left ("Unbound: " ++ x)) Right (lookup x env)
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
```
Look at the `App` line: `eval ((x, va) : closEnv) body` uses **`closEnv`**, NOT the caller's `env`! That single line implements lexical closures.

### Continuations (CPS — Continuation-Passing Style)
A **continuation** `k :: a -> r` represents **"the rest of the computation"** after producing a value of type `a`. Instead of returning a value, a CPS function passes its result to `k`:
```haskell
-- Direct style:
fact :: Int -> Int
fact 0 = 1
fact n = n * fact (n - 1)

-- Continuation-passing style:
factCPS :: Int -> (Int -> r) -> r
factCPS 0 k = k 1
factCPS n k = factCPS (n - 1) (\res -> k (n * res))
```
Why use continuations in interpreters?
1. Makes **evaluation order** explicit (you decide whether `f` or `arg` runs first).
2. Enables **early exit / exceptions / `callCC`** without changing return types—an error handler simply drops `k` and calls a failure continuation!

### Common Pitfalls
- **Dynamic scoping bug:** Writing `eval ((x, va) : env) body` instead of `closEnv` breaks lexical scoping!
- **Forgetting `lookup` shadows from the front:** Always prepend `(x, va) : closEnv` so newer bindings shadow older ones when `lookup` searches left-to-right.

### Key Tricks for Today's Practice
- **Tying the knot for `LetRec f x body rest`:** Because Haskell is lazy, write `let clos = VClos x body ((f, clos) : env) in eval ((f, clos) : env) rest`—`clos` points to itself inside its own `closEnv` without extra constructors!
- **Two-continuation CPS (`evalCPS`):** Pass both `k :: Value -> r` (success) and `kf :: String -> r` (failure). On error, invoke `kf "message"` and drop `k`; on `App`/`Add`, thread `kf` into every nested continuation.
- **Short-circuiting with CPS (`productUntilZeroCPS`):** When `0` is encountered in `go (0:_) _ = 0`, **discard the continuation `k`** and return `0` directly—skipping every pending multiplication!

---

## 3. Practice Questions

> **Starter File:** [Day19.hs](../practise/Day19.hs) | **Run Tests:** `./tests/run_day.sh 19`

0. **Predict Before Running:**
   - What does `eval [] (Let "x" (Lit 1) (Let "f" (Lam "y" (Add (Var "x") (Var "y"))) (Let "x" (Lit 100) (App (Var "f") (Lit 5)))))` return under lexical vs dynamic scoping?
   - What does `productUntilZeroCPS [2,3,0,99]` avoid doing when it hits `0`?
   <details>
   <summary>Prediction Answers</summary>

   - Lexical scoping returns `Right (VInt 6)`; buggy dynamic scoping would return `Right (VInt 105)`.
   - It drops `k` and returns `0` immediately without executing `2 * (3 * ...)`.

   </details>

1. **Extend the Closure Interpreter:**
   - Add `IfZero Expr Expr Expr` and `Sub Expr Expr` (or `Mul`).
   - Add **recursive functions** (`Fix` or `LetRec Name Name Expr Expr`)—think carefully: how does a closure refer to itself in `closEnv` using Haskell laziness ("tying the knot")?
2. **Lexical vs. Dynamic Scoping Test:** Construct an `Expr` equivalent to:
   `let x = 1 in let f = (\y -> x + y) in let x = 100 in f 5`
   Verify your interpreter returns `VInt 6` (lexical), NOT `VInt 105` (dynamic).
3. **CPS Transformations:**
   - Write `mapCPS :: (a -> (b -> r) -> r) -> [a] -> ([b] -> r) -> r`.
   - Write `evalCPS :: Env -> Expr -> (Value -> r) -> (String -> r) -> r` (success continuation + failure continuation!).
   - Write `productUntilZeroCPS :: [Int] -> Int` that immediately jumps out with `0` if any element is `0` without doing multiplications on the way back up.
4. **Debug the Broken Code:** Spot both bugs (one scoping bug, one CPS bug):
   ```haskell
   -- In eval:
   evalBad env (App f arg) = do
     VClos x body _ <- eval env f
     va             <- eval env arg
     eval ((x, va) : env) body

   -- In productUntilZeroCPS:
   prodBad []     k = k 1
   prodBad (0:_)  k = k 0
   prodBad (x:xs) k = prodBad xs (\p -> k (x * p))
   ```
   <details>
   <summary>Debug Fix</summary>

   - `evalBad` ignores `closEnv` and evaluates `body` in caller `env` (dynamic scoping + pattern-match crash if `f` isn't a closure!). Use `closEnv` and match `VClos` in a `case`.
   - `prodBad (0:_) k = k 0` still invokes `k`, performing every pending multiplication `2 * (3 * 0)` on the way out! Drop `k` and return `0` directly.

   </details>

- **Edge Cases to Test:** Unbound variable returning `Left`, applying an `Int` returning `Left`, recursive `LetRec` factorial of `0` and `5`, and `productUntilZeroCPS` with/without `0`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> let e = Let "x" (Lit 1) (Let "f" (Lam "y" (Add (Var "x") (Var "y"))) (Let "x" (Lit 100) (App (Var "f") (Lit 5))))
> eval [] e
Right (VInt 6)
> factCPS 5 id
120
```

</details>

<details>
<summary>Solutions</summary>

1. **Extend the Closure Interpreter (`IfZero`, `Sub`, `Mul`, `LetRec`):**
   ```haskell
   data Expr
     = Lit Int | Var Name
     | Add Expr Expr | Sub Expr Expr | Mul Expr Expr
     | IfZero Expr Expr Expr
     | Lam Name Expr | App Expr Expr
     | Let Name Expr Expr
     | LetRec Name Name Expr Expr
     deriving (Show, Eq)

   binInt :: (Int -> Int -> Int) -> Env -> Expr -> Expr -> Either String Value
   binInt op env a b = do
     va <- eval env a
     vb <- eval env b
     case (va, vb) of
       (VInt x, VInt y) -> Right (VInt (op x y))
       _                -> Left "Type error: expected Int"

   -- Add these equations to eval:
   eval env (Sub a b) = binInt (-) env a b
   eval env (Mul a b) = binInt (*) env a b
   eval env (IfZero c t e) = do
     vc <- eval env c
     case vc of
       VInt 0 -> eval env t
       VInt _ -> eval env e
       _      -> Left "Condition must be Int"
   eval env (LetRec f x body rest) =
     let clos = VClos x body ((f, clos) : env)
     in eval ((f, clos) : env) rest
   ```
2. **Lexical vs. Dynamic Scoping Test:**
   ```haskell
   lexTest :: Expr
   lexTest =
     Let "x" (Lit 1)
       (Let "f" (Lam "y" (Add (Var "x") (Var "y")))
         (Let "x" (Lit 100)
           (App (Var "f") (Lit 5))))
   -- eval [] lexTest == Right (VInt 6)
   -- Because VClos captures [("x", VInt 1)], not the later [("x", VInt 100)].
   ```
3. **CPS Transformations:**
   ```haskell
   mapCPS :: (a -> (b -> r) -> r) -> [a] -> ([b] -> r) -> r
   mapCPS _ []     k = k []
   mapCPS f (x:xs) k = f x (\y -> mapCPS f xs (\ys -> k (y : ys)))

   evalCPS :: Env -> Expr -> (Value -> r) -> (String -> r) -> r
   evalCPS _   (Lit n)   k _  = k (VInt n)
   evalCPS env (Var x)   k kf = maybe (kf ("Unbound: " ++ x)) k (lookup x env)
   evalCPS env (Add a b) k kf =
     evalCPS env a (\va ->
       evalCPS env b (\vb -> case (va, vb) of
         (VInt x, VInt y) -> k (VInt (x + y))
         _                -> kf "Type error in Add") kf) kf
   evalCPS env (Sub a b) k kf =
     evalCPS env a (\va ->
       evalCPS env b (\vb -> case (va, vb) of
         (VInt x, VInt y) -> k (VInt (x - y))
         _                -> kf "Type error in Sub") kf) kf
   evalCPS env (Mul a b) k kf =
     evalCPS env a (\va ->
       evalCPS env b (\vb -> case (va, vb) of
         (VInt x, VInt y) -> k (VInt (x * y))
         _                -> kf "Type error in Mul") kf) kf
   evalCPS env (IfZero c t e) k kf =
     evalCPS env c (\vc -> case vc of
       VInt 0 -> evalCPS env t k kf
       VInt _ -> evalCPS env e k kf
       _      -> kf "Condition must be Int") kf
   evalCPS env (Lam x body) k _ = k (VClos x body env)
   evalCPS env (Let x e1 e2) k kf =
     evalCPS env e1 (\v1 -> evalCPS ((x, v1) : env) e2 k kf) kf
   evalCPS env (LetRec f x body rest) k kf =
     let clos = VClos x body ((f, clos) : env)
     in evalCPS ((f, clos) : env) rest k kf
   evalCPS env (App f arg) k kf =
     evalCPS env f (\vf ->
       evalCPS env arg (\va -> case vf of
         VClos x body closEnv -> evalCPS ((x, va) : closEnv) body k kf
         _                    -> kf "Cannot apply non-function") kf) kf

   productUntilZeroCPS :: [Int] -> Int
   productUntilZeroCPS xs = go xs id
     where
       go []     k = k 1
       go (0:_)  _ = 0
       go (y:ys) k = go ys (\p -> k (y * p))
   ```

</details>
