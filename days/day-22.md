[← Previous: Day 21](day-21.md) | [Index](../README.md) | [Next: Day 23 →](day-23.md)

# Day 22 — Monadic Parsing

- **Phase:** 4 — Interpreters, I/O, Parsing, Applicatives & Monads
- **Syllabus:** Week 9 (Lectures 25–27, Lab 17–18)
- **Topics:** Monadic Parsing
- **Target Time:** 2 hours

---

## 1. Reading Material

- **Course Notes:** Week 9 Lectures 25–27 (Monadic Parsing) & Lab 17–18 (*I/O and Parsing in Haskell*).
- **Supplementary Reading (Optional):**
  - *Programming in Haskell* (Hutton): Ch. 13 (Monadic Parsing — complete implementation of `Parser` and arithmetic expression parser!).

---

## 2. How It Works

### The `Parser` Type
A parser takes an input `String`, consumes a prefix, and returns either failure (`[]`) or a parsed value paired with the unconsumed remainder `[(a, String)]`:

```haskell
import Control.Applicative

newtype Parser a = P (String -> [(a, String)])

parse :: Parser a -> String -> [(a, String)]
parse (P p) inp = p inp

item :: Parser Char
item = P (\inp -> case inp of
  []     -> []
  (x:xs) -> [(x, xs)])
```

### Making `Parser` a `Functor`, `Applicative`, `Monad`, and `Alternative`
```haskell
instance Functor Parser where
  fmap g p = P (\inp -> [(g v, out) | (v, out) <- parse p inp])

instance Applicative Parser where
  pure v = P (\inp -> [(v, inp)])
  pg <*> px = P (\inp -> [(g x, out2)
                         | (g, out1) <- parse pg inp
                         , (x, out2) <- parse px out1])

instance Monad Parser where
  p >>= f = P (\inp -> concat [parse (f v) out | (v, out) <- parse p inp])

instance Alternative Parser where
  empty = P (\_ -> [])
  p <|> q = P (\inp -> case parse p inp of
    []  -> parse q inp
    res -> res)
```

### Derived Primitives & Grammar Rules
From `item`, `Alternative`, and `Monad`, everything builds cleanly:
```haskell
sat :: (Char -> Bool) -> Parser Char
sat p = do
  x <- item
  if p x then return x else empty

char :: Char -> Parser Char
char c = sat (== c)

string :: String -> Parser String
string []     = return []
string (c:cs) = (:) <$> char c <*> string cs

digit :: Parser Char
digit = sat (`elem` ['0'..'9'])

nat :: Parser Int
nat = read <$> some digit    -- 'some' = 1 or more (from Alternative)

space :: Parser ()
space = many (sat (== ' ')) >> return ()

token :: Parser a -> Parser a
token p = space *> p <* space
```

### Handling Operator Precedence & Left-Recursion Trap
Grammar for `+` and `*`:
- `expr ::= term '+' expr | term` (right-associative)
- `term ::= factor '*' term | factor`
- `factor ::= '(' expr ')' | nat`

```haskell
expr, term, factor :: Parser Int
expr = do
  t <- term
  (do _ <- token (char '+')
      e <- expr
      return (t + e)) <|> return t

term = do
  f <- factor
  (do _ <- token (char '*')
      t <- term
      return (f * t)) <|> return f

factor = (token (char '(') *> expr <* token (char ')'))
     <|> token nat
```

### Common Pitfalls
- **Left recursion causes infinite loops!** Never write `expr = (expr <* char '+') ...` because `expr` calls `expr` before consuming any input! Always consume the lower-precedence `term` first (or use `chainl1`).
- **`many` vs `some`:** `many p` succeeds on 0 matches (never fails); `some p` requires $\ge 1$ match (`nat` *must* use `some digit`, not `many digit`, otherwise `read ""` crashes!).
- **Missing imports:** `Control.Applicative (Alternative(..))` is needed for `empty`, `<|>`, `many`, `some`.

### Key Tricks for Today's Practice
- **Signed integers (`int`):** Try `(char '-' *> (negate <$> nat)) <|> nat`—notice `<*` / `*>` keeps only the parsed `nat`!
- **Left-associativity in 6 lines (`chainl1`):** Parse the first operand `a <- p`, then loop in `rest a`: try parsing `(f, b)` via `op` and `p`, recurse `rest (f a b)`, and fall back to `<|> return a`. This handles `10 - 3 - 2 == (10 - 3) - 2 == 5` without left recursion!
- **Returning an AST instead of `Int`:** Swap the operator constructors `(+)`/`(*)` inside `chainl1` for `Add`/`Mul`, and wrap `nat` with `Val <$> token nat`.
- **Reusable `sepBy` combinator:** Write `sepBy p sep = ((:) <$> p <*> many (sep *> p)) <|> pure []` once—then comma-separated lists `[1, 2, 3]` and semicolon-separated `key=val` pairs both become 1-liners!

---

## 3. Practice Questions

> **Starter File:** [Day22.hs](../practise/Day22.hs) | **Run Tests:** `./tests/run_day.sh 22`

0. **Predict Before Running:**
   - What does `parse (many (sat isDigit)) "abc"` return vs `parse (some (sat isDigit)) "abc"`?
   - Why does `parse expr "10 - 3 - 2"` return `9` instead of `5` if `-` uses right-recursive `expr = term - expr`?
   <details>
   <summary>Prediction Answers</summary>

   - `many` succeeds with `[("", "abc")]` (0 matches); `some` fails with `[]` ($\ge 1$ match required).
   - Right recursion groups `10 - (3 - 2) = 9`, whereas `chainl1` groups `(10 - 3) - 2 = 5`.

   </details>

1. **Build `Parser.hs` From Scratch:** Type out `Parser`, `item`, `Functor`, `Applicative`, `Monad`, `Alternative`, `sat`, `char`, `string`, `nat`, `int` (supporting negative numbers like `"-42"`), and `token` without copying.
2. **Extend the Arithmetic Parser:**
   - Add subtraction `-` and division `/` (**left-associatively!** `10 - 3 - 2` must evaluate to `5`, not `9`—implement `chainl1 :: Parser a -> Parser (a -> a -> a) -> Parser a` to do this cleanly).
3. **Parse into an AST:** Instead of returning `Int`, parse `"1 + 2 * (3 + 4)"` into `Expr` (`Val Int | Add Expr Expr | Mul Expr Expr`).
4. **Structured Data Parser:** Write a parser for comma-separated integer lists like `"[1, 2, 3]"` (handling spaces and `[]`), or simple key-value pairs `"age=21; score=95"`.
5. **Debug the Broken Code:** Spot the infinite loop and the `read ""` crash:
   ```haskell
   natBad :: Parser Int
   natBad = read <$> many digit

   exprBad :: Parser Int
   exprBad = (do e <- exprBad; _ <- char '+'; t <- term; return (e + t)) <|> term
   ```
   <details>
   <summary>Debug Fix</summary>

   - `many digit` matches `""` and calls `read ""` (crash!); use `some digit`.
   - `exprBad` calls `exprBad` before consuming input (left recursion $\Rightarrow$ infinite loop!). Parse `term` first (or use `chainl1`).

   </details>

- **Edge Cases to Test:** Left-associative `10 - 3 - 2 == 5` and `20 / 5 / 2 == 2`, negative ints `"-123abc"`, and empty list `"[]"` in `intListP`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> parse expr "2 * (3 + 4)"
[(14,"")]
> parse int "-123abc"
[(-123,"abc")]
> parse (chainl1 (token nat) (token (char '-') *> pure (-))) "10 - 3 - 2"
[(5,"")]
```

</details>

<details>
<summary>Solutions</summary>

1. **Signed Integer Parser (`int`):**
   ```haskell
   int :: Parser Int
   int = (char '-' *> (negate <$> nat)) <|> nat

   symbol :: String -> Parser String
   symbol s = token (string s)
   ```
   *(All core `Parser`, `Functor`, `Applicative`, `Monad`, `Alternative`, `sat`, `char`, `string`, `nat`, `token` definitions are in Section 2.)*
2. **Left-Associative Arithmetic with `-` and `/` (`chainl1`):**
   ```haskell
   chainl1 :: Parser a -> Parser (a -> a -> a) -> Parser a
   chainl1 p op = p >>= rest
     where
       rest a = (do f <- op; b <- p; rest (f a b)) <|> return a

   expr, term, factor :: Parser Int
   expr   = chainl1 term   ((symbol "+" *> pure (+)) <|> (symbol "-" *> pure (-)))
   term   = chainl1 factor ((symbol "*" *> pure (*)) <|> (symbol "/" *> pure div))
   factor = (symbol "(" *> expr <* symbol ")") <|> token int
   ```
3. **Parse into an `Expr` AST:**
   ```haskell
   data Expr = Val Int | Add Expr Expr | Mul Expr Expr deriving (Show, Eq)

   pExpr, pTerm, pFactor :: Parser Expr
   pExpr   = chainl1 pTerm (symbol "+" *> pure Add)
   pTerm   = chainl1 pFactor (symbol "*" *> pure Mul)
   pFactor = (symbol "(" *> pExpr <* symbol ")") <|> (Val <$> token nat)
   ```
4. **Structured Data Parsers (`sepBy`):**
   ```haskell
   import Data.Char (isLower)

   sepBy :: Parser a -> Parser sep -> Parser [a]
   sepBy p sep = ((:) <$> p <*> many (sep *> p)) <|> pure []

   intListP :: Parser [Int]
   intListP = symbol "[" *> sepBy (token int) (symbol ",") <* symbol "]"

   ident :: Parser String
   ident = token (some (sat isLower))

   kvPairsP :: Parser [(String, Int)]
   kvPairsP = sepBy ((,) <$> ident <* symbol "=" <*> token int) (symbol ";")
   ```

**Alternative Solutions (Direct Recursive Parsers, without `some`/`many`/`read`/`chainl1`/`sepBy`):**
```haskell
import Data.Char (ord)

skipSpaces :: Parser ()
skipSpaces = (char ' ' >> skipSpaces) <|> return ()

natRec :: Parser Int
natRec = do
  d <- sat isDigit
  go (ord d - ord '0')
  where
    go acc = (do d <- sat isDigit
                 go (acc * 10 + (ord d - ord '0')))
         <|> return acc

sepByRec :: Parser a -> Parser sep -> Parser [a]
sepByRec p sep = (do x <- p; xs <- rest; return (x : xs)) <|> return []
  where
    rest = (do _ <- sep; x <- p; xs <- rest; return (x : xs)) <|> return []

exprRec, termRec, factorRec :: Parser Int
exprRec = termRec >>= rest
  where
    rest a = (do _ <- symbol "+"; b <- termRec; rest (a + b))
         <|> (do _ <- symbol "-"; b <- termRec; rest (a - b))
         <|> return a
termRec = factorRec >>= rest
  where
    rest a = (do _ <- symbol "*"; b <- factorRec; rest (a * b))
         <|> (do _ <- symbol "/"; b <- factorRec; rest (a `div` b))
         <|> return a
factorRec = (symbol "(" *> exprRec <* symbol ")") <|> token int
```

</details>
