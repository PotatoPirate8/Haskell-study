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

---

## 3. Practice Questions

1. **Substitution Unit Tests:** Test `subst` on:
   - `(λy. x y)[x := y]` (must rename `y` to `y1`, yielding `Lam "y1" (App (Var "y") (Var "y1"))`!).
   - `(λx. x)[x := y]` (must stay `Lam "x" (Var "x")`).
2. **Normal Order Full Reduction:** Write `stepNormal :: Term -> Maybe Term` that *does* reduce inside `Lam` bodies (full $\beta$-reduction to normal form) and compare it with `stepCBN` and `stepCBV`.
3. **Trace Printer:** Write `prettyTerm :: Term -> String` and `traceEval :: Int -> (Term -> Maybe Term) -> Term -> [String]` to print up to `n` reduction steps cleanly.
4. **Church Numerals in Code:** Represent `zero`, `succ`, `add`, and `toInt` (by applying a numeral to `(+1)` / an `Int` constructor if you add `Lit Int | Succ` to `Term`) and test `add two three` with your evaluator!

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> subst "x" (Var "y") (Lam "y" (App (Var "x") (Var "y")))
Lam "y1" (App (Var "y") (Var "y1"))
> evalSteps stepCBN (App (Lam "x" (Var "z")) (App (Lam "w" (App (Var "w") (Var "w"))) (Lam "w" (App (Var "w") (Var "w")))))
Var "z"
```

</details>
