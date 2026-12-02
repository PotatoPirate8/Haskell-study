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

### Key Tricks for Today's Practice
- **Parsing `let` vs `+` cleanly:** Put `pLet <|> chainl1 pTerm (symbol "+" *> pure Add)` at the top expression level (`pExpr`) so `let x = ... in ...` can appear inside `(let x = 10 in x) + x` too!
- **Avoiding keyword/variable collisions:** Because `"let"` and `"in"` are also lowercase words, put `pLet` **before** `Var <$> ident` (or check `x `notElem` ["let", "in"]` inside `ident`) so `"let"` isn't misparsed as a variable name!
- **Full-consumption check in `runEval` / `repl`:** Filter parser results `[e | (e, "") <- parse pExpr line]` so trailing garbage like `"1 +"` or `"2 3"` triggers `"Parse error"` instead of silently succeeding on a prefix.

---

## 3. Practice Questions (End-to-End Mini Language)

> **Starter File:** [Day25.hs](../practise/Day25.hs) | **Run Tests:** `./tests/run_day.sh 25`

0. **Predict Before Running:**
   - What happens if `ident = token (some (sat isLower))` does *not* reject `"let"` and `"in"`, and `pLet` is tried after `Var`?
   - Why should `runEval` require `out == ""` in `parse pExpr s`?
   <details>
   <summary>Prediction Answers</summary>

   - `"let x = 1 in x"` gets misparsed as `Var "let"` leaving `" x = 1 in x"` unconsumed!
   - Otherwise `"1 + 2 extra"` silently parses `1 + 2` and ignores `" extra"` instead of reporting `"Parse error"`.

   </details>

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
5. **Debug the Broken Code:** Spot why `runEvalBad "1 + 2 extra"` succeeds and why `evalBad` fails on nested `let` shadowing:
   ```haskell
   runEvalBad s = case parse pExpr s of
     ((ast, _):_) -> eval [] ast
     []           -> Left "Parse error"

   evalBad env (Let x e1 e2) = do
     v1 <- evalBad env e1
     evalBad (env ++ [(x, v1)]) e2
   ```
   <details>
   <summary>Debug Fix</summary>

   - `runEvalBad` ignores the leftover string `_`; filter for `(ast, "")`!
   - `env ++ [(x, v1)]` appends at the **end**, so `lookup` finds the *outer* `x` instead of the inner shadowed `x`! Prepend `(x, v1) : env`.

   </details>

- **Edge Cases to Test:** Variable shadowing `(let x = 10 in x) + x`, unbound variable error, and trailing invalid tokens (`"1 + 2 extra"`).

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

<details>
<summary>Solutions</summary>

```haskell
module MiniLang where

import Control.Applicative (Alternative(..))
import Data.Char (isDigit, isLower)
import System.IO (hFlush, stdout)

data Expr
  = Lit Int
  | Var String
  | Add Expr Expr
  | Mul Expr Expr
  | Let String Expr Expr
  deriving (Show, Eq)

-- === Parser (from Day 22) ===
newtype Parser a = P (String -> [(a, String)])
parse :: Parser a -> String -> [(a, String)]
parse (P p) = p

item :: Parser Char
item = P (\inp -> case inp of [] -> []; (x:xs) -> [(x, xs)])

instance Functor Parser where
  fmap g p = P (\inp -> [(g v, out) | (v, out) <- parse p inp])
instance Applicative Parser where
  pure v = P (\inp -> [(v, inp)])
  pg <*> px = P (\inp -> [(g x, out2) | (g, out1) <- parse pg inp, (x, out2) <- parse px out1])
instance Monad Parser where
  p >>= f = P (\inp -> concat [parse (f v) out | (v, out) <- parse p inp])
instance Alternative Parser where
  empty = P (const [])
  p <|> q = P (\inp -> case parse p inp of [] -> parse q inp; res -> res)

sat :: (Char -> Bool) -> Parser Char
sat p = item >>= \c -> if p c then return c else empty

char :: Char -> Parser Char
char c = sat (== c)

string :: String -> Parser String
string []     = return []
string (c:cs) = (:) <$> char c <*> string cs

space :: Parser ()
space = many (sat (== ' ')) >> return ()

token :: Parser a -> Parser a
token p = space *> p <* space

symbol :: String -> Parser String
symbol s = token (string s)

nat :: Parser Int
nat = read <$> some (sat isDigit)

int :: Parser Int
int = (char '-' *> (negate <$> nat)) <|> nat

ident :: Parser String
ident = do
  w <- token (some (sat isLower))
  if w `elem` ["let", "in"] then empty else return w

chainl1 :: Parser a -> Parser (a -> a -> a) -> Parser a
chainl1 p op = p >>= rest
  where rest a = (do f <- op; b <- p; rest (f a b)) <|> return a

pExpr, pTerm, pFactor, pLet :: Parser Expr
pExpr   = pLet <|> chainl1 pTerm (symbol "+" *> pure Add)
pTerm   = chainl1 pFactor (symbol "*" *> pure Mul)
pFactor = (symbol "(" *> pExpr <* symbol ")")
      <|> (Lit <$> token int)
      <|> (Var <$> ident)
pLet    = do
  _  <- symbol "let"
  x  <- ident
  _  <- symbol "="
  e1 <- pExpr
  _  <- symbol "in"
  e2 <- pExpr
  return (Let x e1 e2)

-- === Evaluator ===
eval :: [(String, Int)] -> Expr -> Either String Int
eval _   (Lit n)       = Right n
eval env (Var x)       = maybe (Left ("Unbound variable: " ++ x)) Right (lookup x env)
eval env (Add l r)     = (+) <$> eval env l <*> eval env r
eval env (Mul l r)     = (*) <$> eval env l <*> eval env r
eval env (Let x e1 e2) = do
  v1 <- eval env e1
  eval ((x, v1) : env) e2

runEval :: String -> Either String Int
runEval s = case [ast | (ast, "") <- parse pExpr s] of
  (ast:_) -> eval [] ast
  []      -> Left "Parse error"

-- === Interactive REPL ===
repl :: IO ()
repl = do
  putStr "> "
  hFlush stdout
  line <- getLine
  if line == ":q"
    then return ()
    else do
      case runEval line of
        Left err  -> putStrLn err
        Right val -> print val
      repl
```

**Alternative Solution (`pExpr`/`pTerm` via Explicit Recursive Descent, without `chainl1`):**
```haskell
pExprRec, pTermRec :: Parser Expr
pExprRec = pLet <|> (pTermRec >>= restAdd)
  where
    restAdd a = (do _ <- symbol "+"; b <- pTermRec; restAdd (Add a b)) <|> return a

pTermRec = pFactor >>= restMul
  where
    restMul a = (do _ <- symbol "*"; b <- pFactor; restMul (Mul a b)) <|> return a
```

</details>
