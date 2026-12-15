[← Day 19](day-19.md) | [Index](../README.md) | [Day 21 →](day-21.md)

# Day 20 — CEK Machine Rules (R1–R5), Lexical Closures & Continuations

- **Phase:** 4 — Proofs, Laziness, Lambda Calculus, CEK Machine, I/O & Monoids
- **Syllabus:** Week 12 (`CEK Machine Rules.pdf`)
- **Slides & PDFs:** [CEK Machine Rules.pdf](../slides/Week%2012%20Lectures/CEK%20Machine%20Rules.pdf)
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) (§9.3)
- **Target Time:** 2 hours

---

## 1. Reading Material

- **Course Notes:** [CEK Machine Rules.pdf](../slides/Week%2012%20Lectures/CEK%20Machine%20Rules.pdf) (*Lexical Scoping, Closures, Continuations & CEK Transition Rules R1–R5*).
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md §9.3](../SYNTAX_AND_TECHNIQUES.md#93-cek-machine-semantics-w12-cek).

---

## 2. How It Works

### Why Closures & Environments Instead of Substitution?
Capture-avoiding substitution (`Day 19`) copies and renames expressions repeatedly. An abstract machine instead keeps **environments** mapping variables to **closures**:
- **Closure `cl(λ x -> e, E)`:** Bundles a lambda abstraction with the **definition-site environment `E`** so free variables inside `e` keep their lexical bindings even when the function is called later in a different scope (**lexical / static scoping**).

### CEK Machine Grammar (`C | E | K`)
A machine state is a triple `(C | E | K)`:
- **`C`** (**Control**): either an expression `e` to evaluate, or an already-evaluated value/closure `W`.
- **`E`** (**Environment**): maps variable names to closures (`[] | update E x W`).
- **`K`** (**Continuation stack**): represents "what to do next" (`[] | F : K`).

```text
W ::= cl(λ x -> e, E)           -- Value (closure)
F ::= W [-] | [-] e E           -- Evaluation frame (hole [-] marks what is currently focused)
K ::= [] | F : K                -- Continuation stack
E ::= [] | update E x W         -- Environment
```

### The 5 Exact Transition Rules (R1–R5)

| Rule | Before State | After State | Purpose |
|---|---|---|---|
| **R1** | `x \| E1 \| K` | `λ x -> e \| E2 \| K` *(where `lookup x E1 = cl(λ x -> e, E2)`)* | Variable lookup: switches to the closure's **captured environment `E2`** (**lexical scoping**!) |
| **R2** | `e1 e2 \| E \| K` | `e1 \| E \| ([-] e2 E) : K` | Application: evaluate function `e1` first; push argument `e2` + its `E` onto `K` |
| **R3** | `λ x -> e \| E \| K` | `cl(λ x -> e, E) \| E \| K` | Close lambda: freeze `λ x -> e` with current `E` without entering body `e` |
| **R4** | `W \| E1 \| ([-] e E2) : K` | `e \| E2 \| (W [-]) : K` | Switch to argument: now evaluate `e` in `E2` (**Call-by-Value**!) |
| **R5** | `W \| E1 \| (cl(λ x -> e, E2) [-]) : K` | `e \| update E2 x W \| K` | Apply closure: bind `x ↦ W` in closure's `E2` and evaluate body `e` |

*Notes:*
1. **Why R1 switches to `E2`:** If `R1` kept `E1` (the caller's environment), you would get **dynamic scoping** instead of **lexical scoping**! (Also note R1 produces `λ x -> e | E2 | K`, which immediately triggers R3 to yield `cl(λ x -> e, E2) | E2 | K`.)
2. **Why R4 enforces Call-by-Value (CBV):** Before entering the function body `e` via R5, R4 insists on evaluating the argument `e` to a value `W` first.
3. **Arithmetic extension (shown in `CEK Machine Rules.pdf`):** Binary ops like `e1 + e2` follow the same frame pattern: evaluate `e1` (`[-] + e2 E`), then evaluate `e2` (`v1 + [-]`), then compute `v1 + v2`.

### Key Tricks & Pitfalls
- **Do not drop `E` inside `([-] e2 E)`:** When R2 pushes `[-] e2 E`, it **must** save `E` alongside `e2` so that later, even if `e1` evaluated in a different environment `E1`, R4 restores `E2` to evaluate the argument `e2`.
- **R5 extends `E2` (the closure's environment), NOT `E1`:** `update E2 x W` extends the environment captured inside the closure `cl(λ x -> e, E2)`, discarding `E1`.
- **Bridge to `practise/Day19.hs`:** `Day19.hs` tests the same two core ideas in Haskell:
  1. **Lexical closures (`VClos Name Expr Env`):** `Let "x" (Lit 1) (Let "f" (Lam "y" (Add (Var "x") (Var "y"))) (Let "x" (Lit 100) (App (Var "f") (Lit 5))))` evaluates to `VInt 6` (not `105`!).
  2. **Explicit continuations (`mapCPS`, `evalCPS`, `productUntilZeroCPS`):** Passing what-to-do-next `k` explicitly as a function (`k :: Value -> r`), just like the stack `K` in the CEK machine!

---

## 3. Practice Questions

> **Starter File:** [Day19.hs](../practise/Day19.hs) | **Run Tests:** `./tests/run_day.sh 19` (**Partial** — plus **self-contained CEK Machine R1–R5 traces & interpreter** below!)

0. **Predict Before Running:** Without looking at the rules table, answer:
   - Which rule enforces **Call-by-Value**, and why?
   - Which two rules enforce **lexical scoping**?
   - In `Let "x" (Lit 1) (Let "f" (Lam "y" (Add (Var "x") (Var "y"))) (Let "x" (Lit 100) (App (Var "f") (Lit 5))))`, what does `eval []` return and why?
   <details>
   <summary>Prediction Answers</summary>

   - **R4**, because it evaluates the argument `e` to a value `W` before **R5** enters the function body.
   - **R1** (restores `E2` from `cl(λ x -> e, E2)`) and **R5** (evaluates body `e` in `update E2 x W`, ignoring caller environment `E1`).
   - `Right (VInt 6)`: `f` captured `x ↦ VInt 1` at definition time, ignoring the later `x = 100` binding.

   </details>

1. **CEK Trace 1 (Hand-Trace R1–R5):** Trace every `(C | E | K)` transition step (labeling each step with `R1`..`R5`) from start to final value for:
   $$(\lambda x \to \lambda y \to x)\; (\lambda z \to z)\; (\lambda w \to w) \mid [] \mid []$$
2. **CEK Trace 2 (Arithmetic Extension from `CEK Machine Rules.pdf`):** Trace `(λx -> x + 1) (2 + 3) | [] | []` showing how argument `(2 + 3)` is evaluated to `5` before entering `x + 1`.
3. **Verify in a Haskell CEK Interpreter (Self-Contained `CEKDrill.hs`):** Implement `stepCEK :: State -> Maybe State` encoding exact rules **R1–R5** and print all 12 steps of Trace 1 in GHCi!
4. **Lexical Closures & CPS (`Day19.hs`):** Implement:
   - `eval :: Env -> Expr -> Either String Value` (including recursive `LetRec` via cyclic `env'`)
   - `mapCPS :: (a -> (b -> r) -> r) -> [a] -> ([b] -> r) -> r`
   - `evalCPS :: Env -> Expr -> (Value -> r) -> (String -> r) -> r`
   - `productUntilZeroCPS :: [Int] -> Int` (short-circuits immediately on `0` without invoking pending multiplications!).
5. **Debug the Broken Code:** Spot the **dynamic-scoping bug** in `evalBroken` below and fix it:
   ```haskell
   evalBroken :: Env -> Expr -> Either String Value
   evalBroken env (App f arg) = do
     fv <- evalBroken env f
     av <- evalBroken env arg
     case fv of
       VClos x body _ -> evalBroken ((x, av) : env) body
       _              -> Left "not a function"
   ```
- **Edge Cases to Test:** Unbound variable `eval [] (Var "z")`; `LetRec` factorial `fact 5 == VInt 120`; `productUntilZeroCPS [2,3,0,99] == 0` vs `[2,3,4] == 24`; `mapCPS` on `[]`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> :l practise/Day19.hs
> let lexTest = Let "x" (Lit 1) (Let "f" (Lam "y" (Add (Var "x") (Var "y"))) (Let "x" (Lit 100) (App (Var "f") (Lit 5))))
> eval [] lexTest
Right (VInt 6)
> mapCPS (\x k -> k (x + 1)) [1,2,3 :: Int] id
[2,3,4]
> productUntilZeroCPS [2,3,0,99]
0
```

</details>

<details>
<summary>Solutions</summary>

1. **CEK Trace 1 (`(λx -> λy -> x) (λz -> z) (λw -> w)`):**
   Let `I_z = λz -> z`, `I_w = λw -> w`, `K_xy = λx -> λy -> x`.
   ```text
   0.  (K_xy I_z) I_w              | []                    | []
   1.  K_xy I_z                    | []                    | ([-] I_w []) : []               [R2]
   2.  K_xy                        | []                    | ([-] I_z []) : ([-] I_w []) : [] [R2]
   3.  cl(K_xy, [])                | []                    | ([-] I_z []) : ([-] I_w []) : [] [R3]
   4.  I_z                         | []                    | (cl(K_xy, []) [-]) : ([-] I_w []) : [] [R4]
   5.  cl(I_z, [])                 | []                    | (cl(K_xy, []) [-]) : ([-] I_w []) : [] [R3]
   6.  λy -> x                     | [x ↦ cl(I_z, [])]     | ([-] I_w []) : []               [R5]
   7.  cl(λy -> x, [x ↦ cl(I_z,[])]) | [x ↦ cl(I_z, [])]   | ([-] I_w []) : []               [R3]
   8.  I_w                         | []                    | (cl(λy -> x, [x ↦ cl(I_z,[])]) [-]) : [] [R4]
   9.  cl(I_w, [])                 | []                    | (cl(λy -> x, [x ↦ cl(I_z,[])]) [-]) : [] [R3]
   10. x                           | [y ↦ cl(I_w,[]), x ↦ cl(I_z,[])] | []                   [R5]
   11. λz -> z                     | []                    | []                              [R1]
   12. cl(λz -> z, [])             | []                    | []                              [R3]
   ```
2. **CEK Trace 2 (`(λx -> x + 1) (2 + 3)`):**
   ```text
   0. (λx -> x + 1) (2 + 3) | []      | []
   1. λx -> x + 1           | []      | ([-] (2 + 3) []) : []        [R2]
   2. cl(λx -> x + 1, [])   | []      | ([-] (2 + 3) []) : []        [R3]
   3. 2 + 3                 | []      | (cl(λx -> x + 1, []) [-]) : [] [R4]
   4. 5                     | []      | (cl(λx -> x + 1, []) [-]) : [] [+]
   5. x + 1                 | [x ↦ 5] | []                           [R5]
   6. 5 + 1                 | [x ↦ 5] | []                           [lookup x]
   7. 6                     | [x ↦ 5] | []                           [+]
   ```
3. **Self-Contained Haskell CEK Interpreter (`CEKDrill.hs`):**
   ```haskell
   type Var = String
   data Exp = V Var | L Var Exp | A Exp Exp deriving (Eq, Show)
   data Clos = Cl Var Exp Env deriving (Eq, Show)
   type Env = [(Var, Clos)]
   data Frame = ArgFrame Exp Env | FunFrame Clos deriving (Eq, Show)
   type Kont = [Frame]
   data Control = CtrlExp Exp | CtrlVal Clos deriving (Eq, Show)
   type State = (Control, Env, Kont)

   stepCEK :: State -> Maybe State
   stepCEK (CtrlExp (V x), e1, k) =
     case lookup x e1 of
       Just (Cl p b e2) -> Just (CtrlExp (L p b), e2, k)
       Nothing          -> error ("Unbound: " ++ x)
   stepCEK (CtrlExp (A e1 e2), e, k) =
     Just (CtrlExp e1, e, ArgFrame e2 e : k)
   stepCEK (CtrlExp (L x b), e, k) =
     Just (CtrlVal (Cl x b e), e, k)
   stepCEK (CtrlVal w, _, ArgFrame e e2 : k) =
     Just (CtrlExp e, e2, FunFrame w : k)
   stepCEK (CtrlVal w, _, FunFrame (Cl x b e2) : k) =
     Just (CtrlExp b, (x, w) : e2, k)
   stepCEK (CtrlVal _, _, []) = Nothing
   ```
4. **`Day19.hs`:**
   ```haskell
   eval :: Env -> Expr -> Either String Value
   eval _   (Lit n) = Right (VInt n)
   eval env (Var x) = maybe (Left ("Unbound variable: " ++ x)) Right (lookup x env)
   eval env (Add e1 e2) = evalBin (+) env e1 e2
   eval env (Sub e1 e2) = evalBin (-) env e1 e2
   eval env (Mul e1 e2) = evalBin (*) env e1 e2
   eval env (IfZero c t e) = do
     cv <- eval env c
     case cv of
       VInt 0 -> eval env t
       VInt _ -> eval env e
       _      -> Left "IfZero condition must be an integer"
   eval env (Lam x body) = Right (VClos x body env)
   eval env (App f arg) = do
     fv <- eval env f
     av <- eval env arg
     case fv of
       VClos x body closEnv -> eval ((x, av) : closEnv) body
       _                    -> Left "Cannot apply non-function"
   eval env (Let x e1 e2) = do
     v1 <- eval env e1
     eval ((x, v1) : env) e2
   eval env (LetRec f x body rest) =
     let env' = (f, VClos x body env') : env
     in eval env' rest

   evalBin :: (Int -> Int -> Int) -> Env -> Expr -> Expr -> Either String Value
   evalBin op env e1 e2 = do
     v1 <- eval env e1
     v2 <- eval env e2
     case (v1, v2) of
       (VInt a, VInt b) -> Right (VInt (op a b))
       _                -> Left "Arithmetic expects integers"

   mapCPS :: (a -> (b -> r) -> r) -> [a] -> ([b] -> r) -> r
   mapCPS _ []     k = k []
   mapCPS f (x:xs) k = f x (\y -> mapCPS f xs (\ys -> k (y : ys)))

   evalCPS :: Env -> Expr -> (Value -> r) -> (String -> r) -> r
   evalCPS _   (Lit n)      k _   = k (VInt n)
   evalCPS env (Var x)      k err = maybe (err ("Unbound variable: " ++ x)) k (lookup x env)
   evalCPS env (Add e1 e2)  k err = evalBinCPS (+) env e1 e2 k err
   evalCPS env (Sub e1 e2)  k err = evalBinCPS (-) env e1 e2 k err
   evalCPS env (Mul e1 e2)  k err = evalBinCPS (*) env e1 e2 k err
   evalCPS env (IfZero c t e) k err =
     evalCPS env c (\cv -> case cv of
       VInt 0 -> evalCPS env t k err
       VInt _ -> evalCPS env e k err
       _      -> err "IfZero expects integer") err
   evalCPS env (Lam x body) k _   = k (VClos x body env)
   evalCPS env (App f arg)  k err =
     evalCPS env f (\fv ->
       evalCPS env arg (\av ->
         case fv of
           VClos x body closEnv -> evalCPS ((x, av) : closEnv) body k err
           _                    -> err "Cannot apply non-function") err) err
   evalCPS env (Let x e1 e2) k err =
     evalCPS env e1 (\v1 -> evalCPS ((x, v1) : env) e2 k err) err
   evalCPS env (LetRec f x body rest) k err =
     let env' = (f, VClos x body env') : env
     in evalCPS env' rest k err

   evalBinCPS :: (Int -> Int -> Int) -> Env -> Expr -> Expr -> (Value -> r) -> (String -> r) -> r
   evalBinCPS op env e1 e2 k err =
     evalCPS env e1 (\v1 ->
       evalCPS env e2 (\v2 ->
         case (v1, v2) of
           (VInt a, VInt b) -> k (VInt (op a b))
           _                -> err "Arithmetic expects integers") err) err

   productUntilZeroCPS :: [Int] -> Int
   productUntilZeroCPS xs = go xs id
     where
       go []     k = k 1
       go (0:_)  _ = 0
       go (y:ys) k = go ys (\p -> k (y * p))
   ```
5. **Debug Fix:** `evalBroken` ignores `closEnv` (using `_`) and passes the **caller's `env`**, causing dynamic scoping! Fix: `VClos x body closEnv -> eval ((x, av) : closEnv) body`.

</details>
