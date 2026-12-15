[← Day 18](day-18.md) | [Index](../README.md) | [Day 20 →](day-20.md)

# Day 19 — Untyped Lambda Calculus, Encodings, α-Conversion & β-Reduction AST

- **Phase:** 4 — Proofs, Laziness, Lambda Calculus, CEK Machine, I/O & Monoids
- **Syllabus:** Week 11 (`Haskell_Lecture_30.pdf`)
- **Slides & PDFs:** [Haskell_Lecture_30.pdf](../slides/Week%2011%20Lectures/Haskell_Lecture_30.pdf)
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) (§9.2)
- **Target Time:** 2 hours

---

## 1. Reading Material

- **Course Notes:** [Haskell_Lecture_30.pdf](../slides/Week%2011%20Lectures/Haskell_Lecture_30.pdf) (*Lambda Calculus & Implementing Beta Reduction*).
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md §9.2](../SYNTAX_AND_TECHNIQUES.md#92-untyped-lambda-calculus-w11-l30).

---

## 2. How It Works

### Untyped Lambda Calculus Grammar & Conventions
$$E ::= x \mid \lambda x \to E \mid E\; E$$
Only two syntactic constructs beyond variables: **abstraction** ($\lambda x \to E$) and **application** ($E_1\; E_2$). Two binding conventions govern all expressions:
1. **Application is left-associative:** `e1 e2 e3` means `(e1 e2) e3`, **not** `e1 (e2 e3)`.
2. **Abstraction extends as far right as possible:** `\x -> \y -> x y` means `\x -> (\y -> (x y))`, **not** `(\x -> (\y -> x)) y`.

### Classic Lambda Encodings (Lecture 30)
- **Church Booleans & `if`:**
  - $\text{true} \equiv \lambda x \to \lambda y \to x$
  - $\text{false} \equiv \lambda x \to \lambda y \to y$
  - $\text{and} \equiv \lambda p \to \lambda q \to p\; q\; p$
  - $\text{if} \equiv \lambda b \to \lambda t \to \lambda f \to b\; t\; f$
- **Pairs:**
  - $(e_1, e_2) \equiv \lambda v \to v\; e_1\; e_2$
  - $\text{fst } e \equiv e\; (\lambda x \to \lambda y \to x)$
  - $\text{snd } e \equiv e\; (\lambda x \to \lambda y \to y)$
- **Church Numerals (`Day18.hs`):**
  - $0 \equiv \lambda f \to \lambda x \to x$
  - $n \equiv \lambda f \to \lambda x \to f^n\; x$
  - $\text{succ} \equiv \lambda n \to \lambda f \to \lambda x \to f\; (n\; f\; x)$
  - $\text{add} \equiv \lambda m \to \lambda n \to \lambda f \to \lambda x \to m\; f\; (n\; f\; x)$

### Free vs Bound Variables, $\alpha$-Conversion & $\beta$-Reduction
- In $\lambda x \to e$, $x$ is **bound** with scope $e$. Any occurrence of a variable outside any enclosing binder for it is **free**; a term with no free variables is **closed**.
- **$\alpha$-conversion:** $\lambda x \to e \equiv_\alpha \lambda y \to e[x := y]$ **provided $y$ is not free in $e$** (prevents variable capture!).
  - Example: $\lambda x \to \lambda y \to x\; y\; z \equiv_\alpha \lambda x \to \lambda w \to x\; w\; z$, **but NOT** $\lambda x \to \lambda z \to x\; z\; z$ (because $z$ was free and got captured!).
- **$\beta$-reduction:**
  $$(\lambda x \to e_1)\; e_2 \longrightarrow e_1[x := e_2]$$
  Substitute $e_2$ only for **free** occurrences of $x$ in $e_1$, renaming bound variables via $\alpha$-conversion whenever a free variable in $e_2$ would otherwise be captured!

### AST & Why Naive Substitution Fails
```haskell
data Expr = Var String | Lam String Expr | App Expr Expr
  deriving (Eq, Show, Read)

-- BUGGY naive attempt from Lecture 30:
substNaive (Var x)     y e | x == y = e
                           | otherwise = Var x
substNaive (Lam x e1)  y e = Lam x (substNaive e1 y e)
substNaive (App e1 e2) y e = App (substNaive e1 y e) (substNaive e2 y e)
```
Two bugs in `substNaive`:
1. **Shadowing bug:** `(\x -> x)[x := y]` becomes `\x -> y` instead of `\x -> x`!
2. **Variable capture bug:** `(\y -> x y)[x := y]` becomes `\y -> y y` instead of `\y1 -> y y1`!

Correct capture-avoiding `subst x s target` (`Day18.hs`) handles `Lam y body`:
- If `y == x`: stop! `x` is shadowed (`Lam y body`).
- If `y `elem` freeVars s`: pick a fresh name `y'` not in `freeVars s ++ freeVars body ++ [x, y]`, rename `y -> y'` in `body`, then substitute `x := s`.
- Otherwise: `Lam y (subst x s body)`.

### `stepCBN` vs `stepNormal`
- **`stepCBN` (Call-by-Name):** Reduces the leftmost-outermost redex, **never** reducing inside a `Lam` body.
- **`stepNormal` (Normal Order):** Reduces the leftmost-outermost redex, **including** inside `Lam` bodies once no outer redex remains.

### Key Tricks & Pitfalls
- **Slide Typo Warning (Lecture 30):** When showing $\alpha$-equivalence of $\lambda x \to \lambda y \to x\; y\; z$, one slide example writes $\lambda v \to \lambda x \to y\; x\; z$ (with `y` instead of `v` in the body). Always check that every renamed bound variable matches its new binder (`\v -> \x -> v x z`).
- **`freshName` naming in `Day18.hs`:** `TestDay18.hs` expects `subst "x" (Var "y") (Lam "y" (App (Var "x") (Var "y"))) == Lam "y1" (App (Var "y") (Var "y1"))`—so generate fresh names by appending `"1"`, `"2"`, ... (`base ++ show n`).
- **`toInt` via `Succ` and `Lit 0` in `Day18.hs`:** `Day18.hs`'s `Term` includes `Lit Int | Succ`. Applying a Church numeral `t` to `Succ` and `Lit 0` under `stepNormal` reduces `App (App t Succ) (Lit 0)` to `Lit n` (as long as `stepNormal` reduces `App f arg` on the `arg` side too when `f == Succ`!).
- **Omega combinator $(\lambda w \to w\; w)(\lambda w \to w\; w)$:** Diverges if evaluated, yet `((\x -> z) omega)` terminates in 1 step to `z` under `stepCBN`!

---

## 3. Practice Questions

> **Starter Files:** [Day16.hs](../practise/Day16.hs) & [Day18.hs](../practise/Day18.hs) | **Run Tests:** `./tests/run_day.sh 16` & `./tests/run_day.sh 18` (**Direct Match**)

0. **Predict Before Running:** Without opening GHCi, predict:
   - What are the free variables of `(\x -> x (\y -> y x z))`?
   - Reduce `if (and true false) M N` step-by-step using the Lecture 30 encodings.
   - What should `(\y -> x y)[x := y]` reduce to with capture-avoiding substitution?
   <details>
   <summary>Prediction Answers</summary>

   - `["z"]` (`x` and `y` are both bound).
   - `and true false` $\to$ `true false true` $\to$ `false`; then `if false M N` $\to$ `false M N` $\to$ `N`.
   - `\y1 -> y y1` (renaming bound `y` to `y1` before substituting `x := y`).

   </details>

1. **Free Variables (`Day16.hs`):** Implement `freeVarsL :: LTerm -> [String]`.
2. **Capture-Avoiding Substitution & Reducers (`Day18.hs`):** Implement `freeVars`, `freshName`, `subst`, `stepCBN`, `stepNormal`, `prettyTerm`, and `traceEval`.
3. **Church Numerals & `toInt` (`Day18.hs`):** Implement `cZero`, `cSucc`, `cAdd`, `cTwo`, `cThree`, and `toInt :: Term -> Term` so `toInt (App (App cAdd cTwo) cThree) == Lit 5`.
4. **Debug the Broken Code:** Find and fix both bugs in this substitution function:
   ```haskell
   substBad :: String -> Term -> Term -> Term
   substBad x s (Var y)     = if x == y then s else Var y
   substBad x s (App e1 e2) = App (substBad x s e1) (substBad x s e2)
   substBad x s (Lam y e)   = Lam y (substBad x s e)
   ```
- **Edge Cases to Test:** Shadowed binder `subst "x" (Var "y") (Lam "x" (Var "x"))`; variable capture `subst "x" (Var "y") (Lam "y" (App (Var "x") (Var "y")))`; `evalSteps stepCBN (App (Lam "x" (Var "z")) omega)`; `traceEval 3 stepNormal omega`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> :l practise/Day18.hs
> subst "x" (Var "y") (Lam "y" (App (Var "x") (Var "y")))
Lam "y1" (App (Var "y") (Var "y1"))
> let omega = App (Lam "w" (App (Var "w") (Var "w"))) (Lam "w" (App (Var "w") (Var "w")))
> evalSteps stepCBN (App (Lam "x" (Var "z")) omega)
Var "z"
> evalSteps stepNormal (Lam "x" (App (Lam "y" (Var "y")) (Var "x")))
Lam "x" (Var "x")
> toInt (App (App cAdd cTwo) cThree)
Lit 5
```

</details>

<details>
<summary>Solutions</summary>

1. **`Day16.hs`:**
   ```haskell
   freeVarsL :: LTerm -> [String]
   freeVarsL (LVar x)     = [x]
   freeVarsL (LLam x e)   = filter (/= x) (freeVarsL e)
   freeVarsL (LApp e1 e2) = freeVarsL e1 ++ freeVarsL e2
   ```
2. **Capture-Avoiding Substitution & Evaluation (`Day18.hs`):**
   ```haskell
   import Data.List (nub)

   freeVars :: Term -> [Name]
   freeVars (Var x)     = [x]
   freeVars (Lam x e)   = filter (/= x) (freeVars e)
   freeVars (App e1 e2) = nub (freeVars e1 ++ freeVars e2)
   freeVars (Lit _)     = []
   freeVars Succ        = []

   freshName :: [Name] -> Name -> Name
   freshName used base
     | base `notElem` used = base
     | otherwise = head [cand | n <- [1 :: Int ..], let cand = base ++ show n, cand `notElem` used]

   subst :: Name -> Term -> Term -> Term
   subst x s (Var y)
     | x == y    = s
     | otherwise = Var y
   subst x s (App e1 e2) = App (subst x s e1) (subst x s e2)
   subst x s (Lam y body)
     | x == y              = Lam y body
     | y `elem` freeVars s =
         let y' = freshName (freeVars s ++ freeVars body ++ [x, y]) y
         in Lam y' (subst x s (subst y (Var y') body))
     | otherwise           = Lam y (subst x s body)
   subst _ _ (Lit n) = Lit n
   subst _ _ Succ    = Succ

   stepCBN :: Term -> Maybe Term
   stepCBN (App (Lam x body) arg) = Just (subst x arg body)
   stepCBN (App Succ (Lit n))     = Just (Lit (n + 1))
   stepCBN (App f arg)            =
     case stepCBN f of
       Just f' -> Just (App f' arg)
       Nothing -> case f of
                    Succ -> fmap (App Succ) (stepCBN arg)
                    _    -> Nothing
   stepCBN _ = Nothing

   stepNormal :: Term -> Maybe Term
   stepNormal (App (Lam x body) arg) = Just (subst x arg body)
   stepNormal (App Succ (Lit n))     = Just (Lit (n + 1))
   stepNormal (App f arg)            =
     case stepNormal f of
       Just f' -> Just (App f' arg)
       Nothing -> fmap (App f) (stepNormal arg)
   stepNormal (Lam x body) = fmap (Lam x) (stepNormal body)
   stepNormal _            = Nothing

   prettyTerm :: Term -> String
   prettyTerm (Var x)     = x
   prettyTerm (Lam x e)   = "(\\" ++ x ++ " -> " ++ prettyTerm e ++ ")"
   prettyTerm (App e1 e2) = "(" ++ prettyTerm e1 ++ " " ++ prettyTerm e2 ++ ")"
   prettyTerm (Lit n)     = show n
   prettyTerm Succ        = "succ"

   traceEval :: Int -> (Term -> Maybe Term) -> Term -> [String]
   traceEval 0 _ t    = [prettyTerm t]
   traceEval n step t =
     prettyTerm t : case step t of
                      Nothing -> []
                      Just t' -> traceEval (n - 1) step t'
   ```
3. **Church Numerals & `toInt` (`Day18.hs`):**
   ```haskell
   cZero  = Lam "f" (Lam "x" (Var "x"))
   cSucc  = Lam "n" (Lam "f" (Lam "x" (App (Var "f") (App (App (Var "n") (Var "f")) (Var "x")))))
   cAdd   = Lam "m" (Lam "n" (Lam "f" (Lam "x" (App (App (Var "m") (Var "f")) (App (App (Var "n") (Var "f")) (Var "x"))))))
   cTwo   = Lam "f" (Lam "x" (App (Var "f") (App (Var "f") (Var "x"))))
   cThree = Lam "f" (Lam "x" (App (Var "f") (App (Var "f") (App (Var "f") (Var "x")))))

   toInt :: Term -> Term
   toInt t = evalSteps stepNormal (App (App t Succ) (Lit 0))
   ```
4. **Debug Fix:** `substBad` lacks both the `x == y` shadowing check and the `y `elem` freeVars s` $\alpha$-renaming check; use the `subst` definition in Solution 2.

</details>
