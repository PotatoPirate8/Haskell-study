[← Previous: Day 24](day-24.md) | [Index](../README.md) | [Next: Day 26 →](day-26.md)

# Day 25 — Cross-Topic Synthesis (Parser + AST + Interpreter + I/O)

- **Phase:** 5 — Integration, Timed Mocks & Polishing
- **Syllabus:** Integration across Weeks 4–10
- **Topics:** Combining ADTs, `Functor`/`Applicative`/`Monad`, Monadic Parsing, Environments/Closures, and `IO`
- **Target Time:** 2 hours

---

## 1. Reading Material

- Skim your notes from [Day 08](day-08.md) (ASTs), [Day 18](day-18.md)–[Day 19](day-19.md) (Evaluators & Closures), [Day 20](day-20.md) (`IO`), and [Day 22](day-22.md) (Monadic Parsing).

---

## 2. How It Works

Real exam projects rarely test one feature in isolation—they connect **front-end parsing**, **AST transformation**, **evaluation with errors**, and **interactive I/O**:

```text
String ──(Parser)──▶ Expr AST ──(eval env)──▶ Either String Value ──(IO REPL)──▶ Output
```

Key design habits for multi-part exam files:
1. **Define clean types at the top** (`Expr`, `Value`, `Env`) with `deriving (Show, Eq)`.
2. **Test each stage in GHCi before wiring the next:**
   - First verify `parse pExpr "let x = 3 in x + 4"` produces the AST you expect with `""` leftover!
   - Then verify `eval [] ast` returns `Right (VInt 7)`.
   - Only then wrap it in an `IO` REPL loop.
3. **Use `Either String` / `Maybe`** so invalid syntax or unbound variables never crash your program.

---

## 3. Practice Questions (End-to-End Mini Language)

Build a tiny REPL calculator/expression evaluator in `MiniLang.hs`:

1. **AST:**
   ```haskell
   data Expr
     = Lit Int
     | Var String
     | Add Expr Expr
     | Mul Expr Expr
     | Let String Expr Expr
     deriving (Show, Eq)
   ```
2. **Parser (`Parser Expr`):** Support integers, identifiers (`some (sat isLower)`), `+` and `*` with correct precedence, parentheses `( ... )`, and `let x = e1 in e2`.
3. **Evaluator (`eval :: [(String, Int)] -> Expr -> Either String Int`):** Evaluate with lexical scoping and return clear error messages on unbound variables.
4. **Pure + `IO` REPL (`repl :: IO ()`):** Prompt `"> "`, read a line, quit on `":q"`, otherwise parse (require full consumption `out == ""`) and print either `"Parse error"` or the evaluated result.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> eval [] <$> (fst <$> head (parse pExpr "let x = 2 + 3 in x * 4"))
-- Better: test helper runEval :: String -> Either String Int
> runEval "let x = 2 + 3 in x * 4"
Right 20
> runEval "let x = 1 in (let x = 10 in x) + x"
Right 11
```

</details>
