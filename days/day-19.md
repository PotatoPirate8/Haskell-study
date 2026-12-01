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

---

## 3. Practice Questions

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
