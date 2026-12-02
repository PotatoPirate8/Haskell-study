[← Previous: Day 17](day-17.md) | [Index](../README.md) | [Next: Day 19 →](day-19.md)

# Day 18 — Implementing Beta Reduction & Evaluation

- **Phase:** 4 — Interpreters, I/O, Parsing, Applicatives & Monads
- **Syllabus:** Week 8 (Lectures 22–24, Lab 15–16)
- **Topics:** Implementing Beta Reduction, Implementing Evaluation
- **Target Time:** 2 hours

---

## 1. Reading Material

- **Course Notes:** Week 8 Lectures 22–24 (Implementing Beta Reduction, Implementing Evaluation) & Lab 15–16 (*Interpreters*).
- **Supplementary Reading (Optional):**
  - Pierce, *Types and Programming Languages* (TAPL), Ch. 5 & Ch. 7 (Untyped Lambda Calculus implementation concepts).

---

## 2. How It Works

### AST for Lambda Terms
```haskell
type Name = String

data Term
  = Var Name
  | Lam Name Term
  | App Term Term
  deriving (Show, Eq)
```

### Free Variables & Capture-Avoiding Substitution
To implement $e_1[x := e_2]$ safely, there are **three cases for `Lam y body`**:
1. `y == x`: `x` is shadowed by `Lam y`, so do **not** substitute inside `body`!
2. `y /= x` and `y` is **not** free in `e_2`: safe to substitute directly in `body`.
3. `y /= x` and `y` **is** free in `e_2`: **variable capture risk!** Generate a fresh name `y'` not in `freeVars e_2 ++ freeVars body`, rename `y -> y'` in `body`, then substitute.

```haskell
freeVars :: Term -> [Name]
freeVars (Var x)     = [x]
freeVars (Lam x t)   = filter (/= x) (freeVars t)
freeVars (App t1 t2) = freeVars t1 ++ freeVars t2

freshName :: [Name] -> Name -> Name
freshName used base = head [n | n <- candidates, n `notElem` used]
  where candidates = base : [base ++ show i | i <- [(1::Int)..]]

subst :: Name -> Term -> Term -> Term
subst x s (Var y)
  | y == x    = s
  | otherwise = Var y
subst x s (App t1 t2) = App (subst x s t1) (subst x s t2)
subst x s (Lam y body)
  | y == x                 = Lam y body
  | y `notElem` freeVars s = Lam y (subst x s body)
  | otherwise              = Lam y' (subst x s (subst y (Var y') body))
      where y' = freshName (freeVars s ++ freeVars body ++ [x]) y
```

### Single-Step Evaluation: CBN vs CBV
```haskell
-- Call-by-Name single step (outermost redex first, does not reduce under Lam)
stepCBN :: Term -> Maybe Term
stepCBN (App (Lam x body) arg) = Just (subst x arg body)
stepCBN (App t1 t2) = case stepCBN t1 of
  Just t1' -> Just (App t1' t2)
  Nothing  -> Nothing
stepCBN _ = Nothing

-- Call-by-Value single step (reduce argument to a value before substituting)
isValue :: Term -> Bool
isValue (Lam _ _) = True
isValue (Var _)   = True
isValue _         = False

stepCBV :: Term -> Maybe Term
stepCBV (App (Lam x body) arg)
  | isValue arg = Just (subst x arg body)
stepCBV (App t1 t2)
  | not (isValue t1) = (\t1' -> App t1' t2) <$> stepCBV t1
  | otherwise        = App t1 <$> stepCBV t2
stepCBV _ = Nothing

evalSteps :: (Term -> Maybe Term) -> Term -> Term
evalSteps step t = maybe t (evalSteps step) (step t)
```

### Common Pitfalls
- **Forgetting `freeVars body` when picking `y'`:** If `y'` already appears free inside `body`, renaming `y` to `y'` captures that inner variable! Always include both `freeVars s` and `freeVars body` in `used`.
- **Infinite loops in `evalSteps`:** Test with a bounded `takeSteps :: Int -> (Term -> Maybe Term) -> Term -> [Term]` helper so non-terminating terms like `Omega` don't hang GHCi!

### Key Tricks for Today's Practice
- **Full $\beta$-reduction (`stepNormal`):** Start with `stepCBN`, then add two fallbacks: if `t1` in `App t1 t2` cannot step, step `t2` (`App t1 <$> stepNormal t2`); and if the whole term is `Lam x body`, step inside the body (`Lam x <$> stepNormal body`).
- **Bounded trace printer (`traceEval`):** Stop cleanly when step budget hits `0` *or* `step t == Nothing`, returning `[prettyTerm t]` on the last step so infinite loops like `Omega` print `n` steps without hanging.
- **Decoding Church numerals:** Add `Lit Int` and `Succ` primitives (with `stepNormal (App Succ (Lit n)) = Just (Lit (n + 1))`), then apply any Church numeral `n` to `Succ` and `Lit 0` (`App (App n Succ) (Lit 0)`) to reduce it straight to `Lit k`!

---

## 3. Practice Questions

> **Starter File:** [Day18.hs](../practise/Day18.hs) | **Run Tests:** `./tests/run_day.sh 18`

0. **Predict Before Running:**
   - Does `stepCBN` reduce `Lam "x" (App (Lam "y" (Var "y")) (Var "x"))`? What about `stepNormal`?
   - What happens if `freshName` only checks `freeVars s` and forgets `freeVars body`?
   <details>
   <summary>Prediction Answers</summary>

   - `stepCBN` returns `Nothing` (it does not reduce under `Lam`); `stepNormal` steps to `Just (Lam "x" (Var "x"))`.
   - In `(λy. y1 x)[x := y]`, `y1` is not in `freeVars (Var "y")`, so picking `y' = "y1"` would accidentally capture the free `y1` already inside `body`!

   </details>

1. **Substitution Unit Tests:** Test `subst` on:
   - `(λy. x y)[x := y]` (must rename `y` to `y1`, yielding `Lam "y1" (App (Var "y") (Var "y1"))`!).
   - `(λx. x)[x := y]` (must stay `Lam "x" (Var "x")`).
2. **Normal Order Full Reduction:** Write `stepNormal :: Term -> Maybe Term` that *does* reduce inside `Lam` bodies (full $\beta$-reduction to normal form) and compare it with `stepCBN` and `stepCBV`.
3. **Trace Printer:** Write `prettyTerm :: Term -> String` and `traceEval :: Int -> (Term -> Maybe Term) -> Term -> [String]` to print up to `n` reduction steps cleanly.
4. **Church Numerals in Code:** Represent `zero`, `succ`, `add`, and `toInt` (by applying a numeral to `(+1)` / an `Int` constructor if you add `Lit Int | Succ` to `Term`) and test `add two three` with your evaluator!
5. **Debug the Broken Code:** Why does this `subst` fail on `(λy. y y1 x)[x := y]`?
   ```haskell
   substBad x s (Lam y body)
     | y == x                 = Lam y body
     | y `notElem` freeVars s = Lam y (substBad x s body)
     | otherwise              = Lam y' (substBad x s (substBad y (Var y') body))
         where y' = freshName (freeVars s) y
   ```
   <details>
   <summary>Debug Fix</summary>

   - `freshName (freeVars s) y` ignores `freeVars body`, so `y' = "y1"` collides with `y1` in `body`! Pass `freeVars s ++ freeVars body ++ [x]`.

   </details>

- **Edge Cases to Test:** Shadowing `(λx. x)[x := y]`, capture avoidance `(λy. x y)[x := y]`, `stepCBN` discarding `Omega`, and bounded `traceEval` on `Omega`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> subst "x" (Var "y") (Lam "y" (App (Var "x") (Var "y")))
Lam "y1" (App (Var "y") (Var "y1"))
> evalSteps stepCBN (App (Lam "x" (Var "z")) (App (Lam "w" (App (Var "w") (Var "w"))) (Lam "w" (App (Var "w") (Var "w")))))
Var "z"
```

</details>

<details>
<summary>Solutions</summary>

1. **Substitution Unit Tests:**
   ```haskell
   -- (λy. x y)[x := y]
   -- y is free in Var "y", so y is renamed to y1:
   -- subst "x" (Var "y") (Lam "y" (App (Var "x") (Var "y")))
   -- == Lam "y1" (App (Var "y") (Var "y1"))

   -- (λx. x)[x := y]
   -- outer "x" shadows substituted "x", so body is unchanged:
   -- subst "x" (Var "y") (Lam "x" (Var "x"))
   -- == Lam "x" (Var "x")
   ```
2. **Normal Order Full Reduction (`stepNormal`):**
   ```haskell
   stepNormal :: Term -> Maybe Term
   stepNormal (App (Lam x body) arg) = Just (subst x arg body)
   stepNormal (App t1 t2) = case stepNormal t1 of
     Just t1' -> Just (App t1' t2)
     Nothing  -> App t1 <$> stepNormal t2
   stepNormal (Lam x body) = Lam x <$> stepNormal body
   stepNormal _            = Nothing
   -- Unlike stepCBN, stepNormal reduces inside Lam bodies (e.g., λx. (λy. y) x -> λx. x),
   -- and unlike stepCBV, it reduces the outermost redex before evaluating arguments.
   ```
3. **Trace Printer:**
   ```haskell
   prettyTerm :: Term -> String
   prettyTerm (Var x)     = x
   prettyTerm (Lam x t)   = "(λ" ++ x ++ ". " ++ prettyTerm t ++ ")"
   prettyTerm (App t1 t2) = "(" ++ prettyTerm t1 ++ " " ++ prettyTerm t2 ++ ")"

   traceEval :: Int -> (Term -> Maybe Term) -> Term -> [String]
   traceEval 0 _    t = [prettyTerm t]
   traceEval n step t = prettyTerm t : case step t of
     Nothing -> []
     Just t' -> traceEval (n - 1) step t'
   ```
4. **Church Numerals in Code:**
   Extend `Term` with `| Lit Int | Succ`, handle `freeVars` (`[]`), `subst` (unchanged), and add `stepNormal (App Succ (Lit n)) = Just (Lit (n + 1))`:
   ```haskell
   cZero, cSucc, cAdd, cTwo, cThree :: Term
   cZero  = Lam "f" (Lam "x" (Var "x"))
   cSucc  = Lam "n" (Lam "f" (Lam "x" (App (Var "f") (App (App (Var "n") (Var "f")) (Var "x")))))
   cAdd   = Lam "m" (Lam "n" (Lam "f" (Lam "x" (App (App (Var "m") (Var "f")) (App (App (Var "n") (Var "f")) (Var "x"))))))
   cTwo   = App cSucc (App cSucc cZero)
   cThree = App cSucc cTwo

   toInt :: Term -> Term
   toInt num = evalSteps stepNormal (App (App num Succ) (Lit 0))
   -- toInt (App (App cAdd cTwo) cThree) == Lit 5
   ```

**Alternative Solutions (`freeVars` and `freshName` via Direct Recursion, without `filter`/comprehensions):**
```haskell
freeVarsRec :: Term -> [Name]
freeVarsRec (Var x)     = [x]
freeVarsRec (App t1 t2) = freeVarsRec t1 ++ freeVarsRec t2
freeVarsRec (Lam x t)   = removeName x (freeVarsRec t)
  where
    removeName _ [] = []
    removeName n (y:ys)
      | n == y    = removeName n ys
      | otherwise = y : removeName n ys
freeVarsRec _ = []

freshNameRec :: [Name] -> Name -> Name
freshNameRec used base
  | not (inList base used) = base
  | otherwise              = tryIdx 1
  where
    inList _ []     = False
    inList x (y:ys) = x == y || inList x ys
    tryIdx :: Int -> Name
    tryIdx i =
      let cand = base ++ show i
      in if inList cand used then tryIdx (i + 1) else cand
```

</details>
