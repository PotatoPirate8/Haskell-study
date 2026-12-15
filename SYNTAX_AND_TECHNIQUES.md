# COMP2312 (Programming III) — Master Haskell Syntax & Techniques Reference

A complete, deduplicated reference of all Haskell syntax, operators, types, typeclasses, standard library functions, laws, proof methods, evaluation strategies, graph representations, lambda calculus, CEK machine semantics, I/O, and exam patterns across **Weeks 1–12** (Lectures 1–33, Labs 1–4 & 6, Practice Sheets 1–3, `CEK Machine Rules.pdf`, Graph practice PDFs, and `Sample Question Paper.pdf`).

> **Source Citation Key:** `(W1 L1)` = Week 1 Lecture 1; `(W3 Ind)` = `Mathematical_Induction_Examples.pdf`; `(W4 Lab 4)` = Week 4 Lab 4; `(W6 Lab 6)` = Week 6 Lab 6; `(W10 IndEx)` / `(W10 IndDecomp)` / `(W10 CycEx)` = Week 10 Graph PDFs; `(W12 CEK)` = `CEK Machine Rules.pdf`; `(Sample Q#)` = `Sample Question Paper.pdf` Question `#`.

---

## 1. GHC, GHCi, Cabal & Script Conventions

### 1.1 Toolchain & REPL Commands `(W1 Install, L1, L3, L4, L5)`
- **Toolchain:** GHC (`9.6.2` in course notes) & GHCi installed via **GHCup**; HLS (Haskell Language Server) for editor LSP support `(W1 Install, L3)`.
- **Launching:**
  - `ghci` — launch interactive REPL (default prompt `Prelude>`, `:?` for help) `(W1 Install, L3)`.
  - `cabal repl --build-depends filepath` — launch REPL with external package (e.g., `import System.FilePath`) `(W1 Install)`.
- **Essential GHCi Commands & Keystrokes:**
  - `:load <file>` / `:l <file>` — load a `.hs` script `(W1 L3)`.
  - `:reload` / `:r` — reload the current script `(W1 L3)`.
  - `:edit` / `:edit <file>` — open script in configured editor `(W1 L3)`.
  - `:type <expr>` / `:t <expr>` — inspect inferred type of an expression `(W1 L3, W2 L4)`.
  - `:info <Name>` / `:i <Name>` — inspect type/class/instances/operator fixity (verified in GHC 9.6).
  - `:set prompt "ghci>"` — customize REPL prompt `(W1 L1, L3)`.
  - `:set -Wall` — enable compiler warnings (recommended in practice/exam).
  - `let name = expr` — define temporary binding inside GHCi `(W2 L5)`.
  - `:?` — list all GHCi commands `(W1 Install, L3)`.
  - `:quit` / `Ctrl + D` — exit GHCi `(W1 L3)`.
  - `Ctrl + C` — send `SIGINT` to abort infinite evaluation `(W2 L5)`.
  - `Ctrl + L` — clear terminal screen `(W1 L3, W2 L5)`.

### 1.2 Script Structure, Naming & Layout Rules `(W1 L2–L3, W6 L17)`
- **Comments:** `-- single-line` and `{- multi-line -}` `(W1 L1–L2)`.
- **Capitalization rule:**
  - **Lowercase** initial letter: value/function names and type variables (`x`, `addDouble`, `a`, `b`) `(W1 L2, W2 L4)`.
  - **Uppercase** initial letter: concrete type names, type constructors, typeclass names, and data/value constructors (`Int`, `Maybe`, `Eq`, `True`, `Circle`, `Just`) `(W1 L2, W6 L17, W7 L19)`.
- **Order independence:** Top-level definitions in a `.hs` file may reference each other regardless of declaration order `(W1 L3)`.
- **Off-side (layout) rule:** Indentation groups definitions inside `where`, `let ... in`, `do`, and top-level modules; always use spaces (never mix tabs and spaces) `(W1 L1–L3)`.

---

## 2. Core Syntax & Language Constructs

### 2.1 Function Definitions, Application & Precedence `(W1 L1–L2, W5 L13)`
- **Top-level declaration:**
  ```haskell
  addThree :: Int -> Int -> Int -> Int
  addThree x y z = x + y + z
  ```
- **Function application:** Space-separated juxtaposition `f x y`, **left-associative** (`max 4 5` = `(max 4) 5`), and binds **tighter than any infix operator** (`succ 23 * 15` = `(succ 23) * 15`, not `succ (23 * 15)`) `(W1 L1, W5 L13)`.
- **Function type arrow `(->)`:** **Right-associative** (`a -> b -> c` $\equiv$ `a -> (b -> c)`): every Haskell function takes one argument and returns a value or another function (**currying**) `(W5 L13)`.
- **Negative literals:** Must be parenthesized in expressions: `2 * (-45)`, `abs (-10)` `(W1 L1, Sheet 1)`.
- **Infix / Prefix conversion & Sections:**
  - Infix $\to$ prefix: `(+)`, `(*)`, `(==)`, `(!!)`, `(:)` `(W1 Lab 1, W4 L11)`.
  - Prefix $\to$ infix: backticks ``23 `div` 15``, ``14 `elem` xs``, ``x `mod` 2`` `(W1 L1, W2 L5)`.
  - **Operator sections:** `(+3)`, `(*2)`, `(^2)`, `(>3)`, `(3:)`, `(++ "HAHA")`, ``(`elem` ['a'..'z'])`` `(W5 L13–L14)`.
  - **Tuple constructors as functions:** `(,)` builds pairs; `(,,)` builds 3-tuples `(W4 L11, W10 L26)`.
- **Lambda expressions:** `\x y -> x + y` $\equiv$ `\x -> (\y -> x + y)` `(W11 L28, L30)`.
  - Application is left-associative (`e1 e2 e3` = `(e1 e2) e3`), and a lambda body extends as far right as possible (`\x -> \y -> x y` = `\x -> (\y -> x y)`) `(W11 L30)`.

### 2.2 Conditionals, Guards, `where`, `let`, and `case` `(W1–W5, W10)`
- **`if ... then ... else ...`:** An **expression** (both `then` and `else` are mandatory and must have the same type); usable inside any expression or list comprehension `(W1 Sheet 2, W2 L6, W3 L9)`:
  ```haskell
  if x < 10 then "BOOM!" else "BANG!"
  ```
- **Guards (`|`):** Function-level (and `case`-level) Boolean branching tested top-down; `otherwise` is `True` `(W1 L3, W3 L9)`:
  ```haskell
  bmiCategory weight height
    | bmi <= 18.5 = "Underweight"
    | bmi <= 25.0 = "Normal weight"
    | otherwise   = "Obese"
    where bmi = weight / (height ^ 2)
  ```
  - **Guards vs `if/then/else` `(W3 L9)`:** Guards shine for 3+ Boolean conditions and pair with pattern matching + `where` bindings; `if/then/else` is an expression usable inline anywhere.
- **`where` clause:** Attached to a function equation; shares local bindings/helpers across all guards of that equation `(W3 L9, W4 L10, W5 L14)`.
- **`let ... in ...`:** An **expression** introducing local bindings (`let a = ... in ...`), also used for cyclic mutual recursion (`let x = 0 : y; y = 1 : x in x`) and inside `do` blocks without `in` `(W5 L14, W9 L24, W12 L32)`.
- **`case ... of`:** Expression-level pattern matching (used e.g. in inductive graph decomposition with `match v g`) `(W10 IndDecomp)`:
  ```haskell
  case match v g of
    (Nothing, g') -> ...
    (Just ctx, g') -> ...
  ```

### 2.3 Pattern Matching `(W4 L12, W5 L13)`
Patterns are checked **top-down** and bind structure components:
- **Literals & wildcards:** `0`, `'a'`, `False`, `""`, `_` `(W4 L12)`.
- **Tuples:** `(x, y)`, `(x, True, _)`, `((_, y), (True, z))` `(W4 L12)`.
- **Lists & Strings (`[Char]`):** `[]`, `[x]`, `(x:[])`, `(x:xs)`, `(x:y:ys)`, `(_:'a':_)`, `(_:(_:_:x:_):_)` `(W4 L12)`.
  - **Parenthesis rule:** Always write `(x:xs)` in function arguments (`head' (x:_) = x`), never `head' x:_ = x`, because application binds tighter than `(:)` `(W4 L12)`.
- **As-patterns (`@`):** `all@(x:xs)` binds both the whole value (`all`) and its destructured parts `(W4 L12, W5 L13)`.
- **Records:** `Car {company = c, model = m, year = y}` `(W6 L17)`.
- **Patterns vs Guards `(W4 L12)`:** Use **pattern matching** when branching on constructor/value shape; use **guards** when branching on Boolean predicates (`<`, `>`, `<=`, etc.).
- **Non-exhaustive pattern pitfall:** Missing a pattern compiles (unless `-Wall`/`-Wincomplete-patterns` warns) and crashes at runtime with `Non-exhaustive patterns in function ...` `(W4 L12)`.

### 2.4 Lists, Ranges & List Comprehensions `(W2 L5–L6, Sheet 3)`
- **List literals & cons sugar:** `[1,2,3]` $\equiv$ `1 : 2 : 3 : []`. Lists are **homogeneous, immutable, singly linked, and lazy** `(W2 L5, Sheet 3)`.
- **Texas ranges:** `[1..20]`, `['a'..'z']`, `[2,4..20]`, `[13,26..]`, `[20,19..1]` `(W2 L5)`.
  - **Range pitfalls `(W2 L5, Sheet 3)`:**
    1. `[20..1]` evaluates to `[]` (default step is `+1`; must write `[20,19..1]`).
    2. `[1,2,4,8,16..100]` cannot infer geometric steps (step is linear `2 - 1 = 1` $\implies$ `[1..100]`).
    3. Float ranges (`[0.1, 0.3 .. 1]`) suffer IEEE floating-point drift; avoid floats in ranges.
- **List comprehensions:** `[output | x <- gen1, y <- gen2, pred1, pred2]` `(W2 L6)`.
  - **Later generators vary faster** (nested-loop order) `(W2 L6)`.
  - **Dependent generators:** Later generators may reference earlier variables (`[y <- [x..3]]` after `x <- [1..3]`), never the reverse `(W2 L6)`.
  - **Pattern matching & wildcards in generators:** `[(x,y) <- pairs xs]`, `[1 | _ <- xs]` `(W2 L6, W5 L13)`.

---

## 3. Operators: Precedence & Associativity (Verified in GHC 9.6)

| Precedence | Associativity | Operator(s) | Category & Key Notes | Source |
|---|---|---|---|---|
| 10 (highest) | Left | *Function application* `f x` | Tighter than every operator | `(W1 L1, W5 L13)` |
| 9 | Right | `.` | Function composition: `(f . g) x = f (g x)` | `(W1 Lab 1, W5)` |
| 9 | Left | `!!`, `!` | List indexing (`O(n)`, partial) / `Data.Array` indexing | `(W2 L5, W9 L24)` |
| 8 | Right | `^` | Integral exponentiation (`(Num a, Integral b) => a -> b -> a`) | `(W1 Lab 1)` |
| 7 | Left | `*`, `/` | Multiply (`Num`) / Fractional division (`Fractional`) | `(W1 L1)` |
| 6 | Left | `+`, `-` | Addition / subtraction (`Num`) | `(W1 L1)` |
| 6 | Right | `<>` | `Semigroup`/`Monoid` append (modern `mappend`) | `(W12 L33)` |
| 5 | Right | `:`, `++` | Cons (`O(1)` prepend) / Append (`O(n)` in left list) | `(W2 L5)` |
| 5 (FGL) | Right | `&` | Inductive graph `embed` (`Context a b -> gr a b -> gr a b`) | `(W10 L25, IndEx)` |
| 4 | Non-assoc | `==`, `/=`, `<`, `<=`, `>`, `>=` | Equality & ordering (`Eq`, `Ord`); cannot chain `x == y == z` | `(W1 L1, Lab 1, W4 L11)` |
| 4 | Left | `<$>`, `<*>` | Infix `fmap` / Applicative sequential apply | `(W10 L26)` |
| 3 | Right | `&&` | Logical AND (short-circuits on `False`) | `(W1 L1, W4 L12)` |
| 2 | Right | `||` | Logical OR (short-circuits on `True`) | `(W1 L1)` |
| 1 | Left | `>>` | Sequential monadic/applicative action discarding first result | `(W10 L26)` |
| 0 (lowest) | Right | `$`, `$!` | Low-precedence application / Strict (WHNF) application | `(W1 L1, W6 L17, W11 L29)` |

*(Custom backwards-application operator in Zippers: `x :- f = f x`, `(W8 L23)`.)*

---

## 4. Type System & Algebraic Data Types

### 4.1 Built-in Types & Type Annotations `(W1 L2, W2 L4, W4 L11)`
- `Int` (bounded machine integer, fast) vs `Integer` (arbitrary-precision) `(W1 L2, W2 L4)`.
- `Float` vs `Double` (single vs double precision IEEE floating point) `(W1 L2, W2 L4)`.
- `Bool` (`True`, `False`), `Char` (`'a'`), `String` (`type String = [Char]`) `(W1 L2, W2 L4)`.
- `[a]` (lists), `(a, b)` / tuples (heterogeneous, fixed arity), `()` (unit type & value) `(W2 L4)`.
- `Ordering` (`LT | EQ | GT`) `(W4 L11, W12 L33)`.
- `Maybe a` (`Nothing | Just a`) `(W2 Lab 2, W6 L17, W8 L22)`.
- `Either a b` (`Left a | Right b`) `(W8 L22)`.
- **Explicit expression annotation:** `read "4" :: Int`, `20 :: Double`, `(5 :: Int)` `(W4 L11)`.

### 4.2 `type` vs `newtype` vs `data` `(W6 L16–L18, W12 L33)`

| Keyword | Purpose | Restrictions & Type Safety | Example | Source |
|---|---|---|---|---|
| `type` | Alias / synonym for existing type | **No type safety** (interchangeable); **cannot** partially apply; **cannot** be recursive | `type Pos = (Int, Int)`<br>`type Assoc k v = [(k, v)]` | `(W6 L16, W12 L33)` |
| `newtype` | Distinct wrapper around an existing type (for new typeclass instances) | **Exactly 1 constructor and 1 field**; zero runtime wrapper overhead | `newtype Sum a = Sum { getSum :: a }` | `(W12 L33)` |
| `data` | Brand-new algebraic data type (sum & product types) | **Any** number of constructors & fields; full type safety; supports recursion & `deriving` | `data Shape = Circle Point Float \| Rectangle Point Point` | `(W6 L17–L18, W12 L33)` |

### 4.3 `data` Features, Records, Recursive & Tree Types `(W6 L17–L18, W7 L20–L21)`
- **Value constructors are functions:** `:t Circle` $\implies$ `Point -> Float -> Shape`; can be partially applied and passed to `map` `(W6 L17)`.
- **Type parameters & Type constructors:** In `data Maybe a = Nothing | Just a`, `Maybe` is a **type constructor** (kind `* -> *`), not a concrete type (`*`) `(W6 L17, W8 L22)`. Avoid over-parameterising when concrete types suffice `(W6 L17)`.
- **Record syntax:** Automatically generates projection accessors (`firstName :: Person -> String`) and supports named construction & matching `(W6 L17)`:
  ```haskell
  data Car = Car { company :: String, model :: String, year :: Int } deriving (Show)
  ```
- **Constructor design best practice (Red-Black Tree case study) `(W7 L20)`:**
  - Prefer distinct algebraic constructors (`data RBTree a = Leaf a | RedNode a (RBTree a) (RBTree a) | BlackNode a (RBTree a) (RBTree a)`) over `String` colour tags (`"Red"` allows silent typos) or `Bool` tags (opaque).
- **Standard Recursive & Tree Variations Covered:**
  - Peano naturals: `data Nat = Zero | Succ Nat` `(W6 L18)`
  - Custom list: `data MyList a = Empty | Cons a (MyList a)` `(W6 L18)`
  - Arithmetic AST: `data Expr = Lit Int | Add Expr Expr | Mul Expr Expr | Neg Expr` `(W6 L18)`
  - Mutually recursive types: `data EvenList a = EvenEmpty | EvenCons a (OddList a)` & `data OddList a = OddCons a (EvenList a)` `(W6 L18)`
  - **5 Tree Variations `(W7 L20–L21)`:**
    1. Leaf-labelled: `data LTree a = Leaf a | Node (LTree a) (LTree a)`
    2. Internal-labelled: `data ITree a = Leaf | Node (ITree a) a (ITree a)` (or `BinTree a`)
    3. Mixed-labelled: `data DTree a b = Leaf a | Node (DTree a b) b (DTree a b)`
    4. Multi-way / Rose tree: `data MTree a = Node a [MTree a]`
    5. Multi-way mixed: `data RTree a b = RLeaf a | RNode b [RTree a b]`

---

## 5. Typeclasses, Instances, `deriving`, & Laws

### 5.1 Core Built-in Typeclasses `(W4 L11, W7 L19, W8 L22, W10 L26, W12 L33)`
1. **`Eq`:** `(==)`, `(/=)`. All basic types & containers **except functions** `(W4 L11)`.
2. **`Ord` (`Eq a => Ord a`):** `(<)`, `(<=)`, `(>)`, `(>=)`, `min`, `max`, `compare :: a -> a -> Ordering`. `False < True`; `Nothing < Just x`; lists & tuples compare lexicographically `(W4 L11, W7 L19)`.
3. **`Show`:** `show :: Show a => a -> String` (not functions) `(W4 L11)`.
4. **`Read`:** `read :: Read a => String -> a`.
   - **Ambiguity trap:** `read "4"` alone fails with `Ambiguous type variable`; fix with typed context (`read "5" - 2`) or annotation (`read "4" :: Int`) `(W4 L11)`.
5. **`Enum`:** Sequential types usable in `[a..b]` ranges; supports `succ`, `pred` (`()`, `Bool`, `Char`, `Ordering`, `Int`, `Integer`, `Float`, `Double`) `(W4 L11)`.
6. **`Bounded`:** Polymorphic constants `minBound`, `maxBound` `(W4 L11)`.
7. **`Num`, `Integral`, `Floating`, `Fractional`:**
   - `Num`: `+`, `-`, `*`, `negate`, `abs` (`Int`, `Integer`, `Float`, `Double`).
   - **Type mixing trap:** `(5 :: Int) * (6 :: Integer)` fails; `5 * (6 :: Integer)` works because literal `5 :: Num t => t` unifies with `Integer` `(W4 L11)`.
   - `Integral`: `div`, `mod` (`Int`, `Integer`); `Fractional`: `/`; `Floating`: `sqrt`, `pi` `(W1 L1, Sheet 1, W4 L11)`.
8. **`Ix` (`Data.Ix`, `Ord a => Ix a`):** Array/graph index ranges `(W12 L33)`:
   ```haskell
   class (Ord a) => Ix a where
     range   :: (a, a) -> [a]
     index   :: (a, a) -> a -> Int
     inRange :: (a, a) -> a -> Bool
   rangeSize :: Ix a => (a, a) -> Int
   ```
   Tuple instance `(Ix a, Ix b) => Ix (a, b)` maps 2D bounds to row-major indices `(W12 L33)`.

### 5.2 Defining `class`, `instance`, and `deriving` `(W7 L19)`
```haskell
class Eq a => MyOrd a where
  leq :: a -> a -> Bool
  min' :: a -> a -> a
  min' x y = if leq x y then x else y   -- default method

instance MyOrd Bool where
  leq False _ = True
  leq True  y = y
```
- **`deriving (Show, Eq, Ord, Enum, Bounded, Read)`:**
  - Derived `Ord` & `Enum` follow **constructor declaration order** (`Mon < Tue < ... < Sun`) `(W7 L19)`.
  - **Deriving failure rule:** Every type inside every constructor must implement the derived class (`data Doc a = Doc String (a -> a) deriving Eq` **fails** because `a -> a` has no `Eq` instance) `(W7 L19)`.

### 5.3 `Functor` (`* -> *`) & Functor Laws `(W8 L22, W11 L27)`
```haskell
class Functor f where
  fmap :: (a -> b) -> f a -> f b
```
- **Kind requirement:** `f` must have kind `* -> *` (so `[]`, `Maybe`, `MTree`, `Box`, and **partially applied** `Either a` are `Functor`s, not `Either` or `Int`) `(W8 L22)`.
- **Functor Laws:**
  1. **Identity:** `fmap id x == x`
  2. **Composition:** `fmap (f . g) x == (fmap f . fmap g) x`

### 5.4 `Applicative` (`Control.Applicative`) `(W10 L26)`
```haskell
class Functor f => Applicative f where
  pure  :: a -> f a
  (<*>) :: f (a -> b) -> f a -> f b

(<$>) :: Functor f => (a -> b) -> f a -> f b
f <$> x = fmap f x
```
- **Applicative style:** `f <$> x <*> y <*> z` applies pure `f` across effectful/wrapped arguments `(W10 L26)`.
- **Standard instances covered:**
  - `Maybe`: short-circuits on `Nothing` (`(\a i e -> i - e) <$> age form <*> income form <*> expenses form`).
  - `[]`: Cartesian product (`fs <*> xs = [f x | f <- fs, x <- xs]`, `pure x = [x]`).
  - `IO`: sequences actions left-to-right (`(++) <$> getLine <*> getLine`).
  - `ZipList` (`getZipList` to unwrap; no `Show`): zips pairwise (`pure x = ZipList (repeat x)`, `ZipList fs <*> ZipList xs = ZipList (zipWith (\f x -> f x) fs xs)`).

### 5.5 `Monoid` (`Data.Monoid`) & Laws `(W12 L33)`
```haskell
class Monoid m where
  mempty  :: m
  mappend :: m -> m -> m      -- modern operator: (<>)
  mconcat :: [m] -> m
  mconcat = foldr mappend mempty
```
- **Monoid Laws:**
  1. Left identity: `mempty <> x == x`
  2. Right identity: `x <> mempty == x`
  3. Associativity: `(x <> y) <> z == x <> (y <> z)`
- **Standard instances (`*` kind):**
  - `[a]`: `mempty = []`, `mappend = (++)`.
  - `Sum a` / `Product a` (`newtype`, `Num a =>`): `(Sum 0, +)` / `(Product 1, *)` with `getSum` / `getProduct`.
  - `Any` / `All` (`newtype` around `Bool`): `(Any False, ||)` / `(All True, &&)` with `getAny` / `getAll`.
  - `Ordering`: `mempty = EQ`; `LT <> _ = LT`, `EQ <> y = y`, `GT <> _ = GT` (left-biased lexicographic tie-breaker).
  - `Maybe a` (`Monoid a =>`): `mempty = Nothing`; `Just x <> Just y = Just (x <> y)`; `Nothing` acts as identity.

---

## 6. Standard Library / Prelude Inventory (Weeks 1–12)

### 6.1 Prelude Functions
- **Booleans, Equality & Ordering:** `not :: Bool -> Bool`, `and :: [Bool] -> Bool`, `compare :: Ord a => a -> a -> Ordering`, `min`, `max`, `id :: a -> a`, `flip :: (a -> b -> c) -> b -> a -> c`, `(.)`, `($)`, `($!)`, `error :: String -> a` `(W1, W3, W5, W6, W11)`.
- **Numeric / Enum / Bounded:** `div`, `mod`, `negate`, `abs`, `sqrt`, `pi`, `even`, `odd`, `succ`, `pred`, `minBound`, `maxBound`, `fromIntegral` (used in `Day01` / type bridging), `isInfinite`, `isNaN` `(W1, W4, W8 L22)`.
- **Show / Read / Strings:** `show`, `read`, `words :: String -> [String]`, `unwords :: [String] -> String` `(W4, W6 Lab 6, W12 L32)`.
- **Tuples:** `fst :: (a, b) -> a`, `snd :: (a, b) -> b` (pairs only) `(W2 L6)`.
- **Lists & HOFs:**
  - Partial list destructors (crash on `[]`): `head`, `tail`, `init`, `last`, `(!!)`, `maximum`, `minimum` `(W2 L5)`.
  - Safe list helpers: `null`, `length`, `take`, `drop`, `takeWhile`, `splitAt`, `reverse`, `elem`, `sum`, `product`, `concat` `(W2, W4, W5, W11)`.
  - Infinite & repeating lists: `cycle`, `repeat`, `replicate` `(W2 L5)`.
  - Pairing & HOFs: `zip`, `zipWith`, `map`, `filter`, `foldr :: (a -> b -> b) -> b -> [a] -> b`, `foldl :: (b -> a -> b) -> b -> [a] -> b` `(W2, W5)`.
- **I/O (`Prelude`):** `getLine :: IO String`, `readLn :: Read a => IO a`, `putStr :: String -> IO ()`, `putStrLn :: String -> IO ()`, `putChar :: Char -> IO ()`, `print :: Show a => a -> IO ()`, `return :: Monad m => a -> m a`, `sequence :: Monad m => [m a] -> m [a]` `(W10 L26, W12 L32)`.

### 6.2 Imported Modules Referenced in Lectures & Labs
- **`Data.Char`:** `toUpper`, `toLower` `(W4 L10, L12; W6 Lab 6; W12 L32)`.
- **`Data.List`:** `sort` `(W6 Lab 6)`, `foldl'` (strict left fold) `(W10 CycEx)`.
- **`Control.Applicative`:** `Applicative(..)`, `(<$>)`, `ZipList(..)` `(W10 L26)`.
- **`Control.Monad`:** `when`, `mapM`, `mapM_`, `forever`, `forM` `(W10 CycEx, W12 L32)`.
- **`Data.Monoid`:** `Monoid(..)`, `Sum(..)`, `Product(..)`, `Any(..)`, `All(..)`, `(<>)` `(W12 L33)`.
- **`Data.Array` & `Data.Graph`:** `Array`, `Vertex`, `array`, `(!)`, `indices`, `buildG`, `reachable` `(W9 L24, Sample Q9)`.
- **`Data.Ix`:** `Ix(..)`, `rangeSize` `(W12 L33)`.
- **`Data.Graph.Inductive.Graph` (FGL):** `Node`, `Adj`, `Context`, `Decomp`, `Gr`, `empty`, `embed`, `(&)`, `match`, `matchAny`, `isEmpty`, `labNodes`, `labEdges`, `prettyPrint` `(W10 L25, IndEx, IndDecomp)`.
- **`System.FilePath`:** `cabal repl --build-depends filepath` `(W1 Install)`.

---

## 7. Core Programming Techniques

### 7.1 Recursion Patterns `(W3 L7–L8, W4 L10, W4 Lab 4)`
- **Structural recursion:** Base case(s) match smallest constructors (`0`, `[]`, `Leaf`); recursive case reduces toward base case (`n - 1`, `xs`, subtrees) `(W3 L7–L8)`.
- **Multiple base cases:** `fib` (`0`, `1`), `isSorted` (`[]`, `[_]`), `take'`/`drop'`/`zip'` `(W3 L8)`.
- **Mutual recursion:** Functions calling each other (`isEven`/`isOdd`, `takeEven`/`takeOdd`, Hofstadter `female`/`male`, `makeUpper`/`makeLower`) `(W4 L10)`.
- **Tail recursion & Accumulators (`go ... acc`):** Recursive call is the **very last operation**; eliminates pending stack work (`factorial'`, `reverseTR` using `(:)` for $O(n)$ instead of `(++)` $O(n^2)$) `(W4 L10, W5 L15)`.
  - **Strict accumulator pitfall `(W11 L29)`:** In lazy Haskell, `go (acc + x) xs` builds a heap of thunks `((0+1)+2)+3`; use `(go $! (acc + x)) xs` or `Data.List.foldl'` for $O(1)$ space.
- **Divide-and-conquer & Backtracking `(W4 Lab 4, W5 L14)`:** `mergeSort` (`splitAt (length xs `div` 2)`), `quicksort`, `towersOfHanoi`, `permutations`, `subsetSum`.

### 7.2 Higher-Order Functions & Folds `(W5 L13–L15, W6 Lab 6)`
- **`foldr` vs `foldl` argument order trap:**
  - `foldr (\elem acc -> ...)` (`a -> b -> b`): replaces `(:)` with `f` and `[]` with `v`; **works on infinite lists** when `f` is lazy in its 2nd arg (e.g., `takeWhileR`) `(W5 L15, W6 Lab 6)`.
  - `foldl (\acc elem -> ...)` (`b -> a -> b`): left-associative accumulator loop `(W5 L15)`.
- **Key idioms:** `composeAll = foldr (.) id`; `applyToAll fs x = map (flip ($) x) fs`; `subtotal` & `triangular` self-referential lazy streams `(W5 L13, W6 Lab 6)`.

### 7.3 Zippers `(W8 L23)`
- Solve immutable tree navigation/editing without pointers in $O(1)$ per step / $O(\text{depth})$ rebuild:
  ```haskell
  data Tree a      = Leaf | Node a (Tree a) (Tree a)
  data Direction a = L a (Tree a) | R a (Tree a)   -- parent value + unvisited sibling
  type Trail a     = [Direction a]
  type Zipper a    = (Tree a, Trail a)

  goLeft  (Node x l r, ts) = (l, L x r : ts)
  goRight (Node x l r, ts) = (r, R x l : ts)
  goUp    (t, L x r : ts)  = (Node x t r, ts)
  goUp    (t, R x l : ts)  = (Node x l t, ts)
  ```
- Note: Naive `[Direction]` without parent/sibling cannot implement `goUp`. Production/test variants wrap results in `Maybe (Zipper a)` to avoid partiality on `Leaf` or `[]`.

### 7.4 Three Graph Representations `(W9 L24, W10 L25, CycEx, IndEx, IndDecomp)`

| Approach | Core Types & Construction | Pros | Cons | Source |
|---|---|---|---|---|
| **1. Indexed (`Data.Array` / `Data.Graph`)** | `type Table a = Array Vertex a`<br>`type Graph = Table [Vertex]`<br>`array (0, n) [...]`, `g ! u`, `indices g` | Fast $O(1)$ lookup by ID; stdlib `buildG`/`reachable` | Non-structural; immutable; no edge labels in `Table [Vertex]` | `(W9 L24, Sample Q9)` |
| **2. Cyclic ("Tying the Knot")** | `data Graph a = GNode a (Graph a)` or `GGraph a = GGNode a [GGraph a]`<br>Lazy mutual `let`/`where` (`table' = map ... table'`) | Direct pointer-like traversal; no ID lookups after build | Cannot build incrementally; easy to infinite-loop on traversal without `visited` tracking | `(W9 L24, W10 CycEx, Sample Q10)` |
| **3. Inductive (FGL `Data.Graph.Inductive.Graph`)** | `type Context a b = (Adj b, Node, a, Adj b)`<br>`empty`, `embed` / `(&)`, `match`, `matchAny`, `isEmpty` | Order-independent construction; structural recursion (`gmap`, DFS/BFS via `match`) | Must decompose via `match` to prevent revisiting cycles | `(W10 L25, IndEx, IndDecomp)` |

- **Doubly linked list via tying the knot `(W9 L24)`:**
  ```haskell
  data DLList a = Empty | Node a (DLList a) (DLList a)
  mkDLList' []     _    = Empty
  mkDLList' (x:xs) prev = let cur = Node x prev (mkDLList' xs cur) in cur
  ```
- **Cycle-safe reachability (`Sample Q9–Q10`):** When traversing cyclic graphs, maintain a `visited` list/set of node IDs (or remove matched contexts in FGL) so cycles terminate.

---

## 8. Proof Techniques `(W3 L7, W3 Ind, W11 L27)`

### 8.1 Mathematical Induction `(W3 L7, W3 Ind)`
For statement $P(n)$, $n \ge n_0$:
1. **Base Case:** Prove $P(n_0)$.
2. **Inductive Hypothesis (IH):** Assume $P(k)$ holds for arbitrary $k \ge n_0$.
3. **Inductive Step:** Using IH, prove $P(k+1)$.
4. **Conclusion:** Therefore $P(n)$ holds for all $n \ge n_0$.
*(Covered examples: $\sum_{i=1}^n i = \frac{n(n+1)}{2}$, geometric series $\sum_{i=0}^n r^i = \frac{r^{n+1}-1}{r-1}$, odd sum $= n^2$, $2 \mid (n^2+n)$, $2^n > n$.)*

### 8.2 Equational Reasoning & Structural Induction `(W11 L27)`
- **Equational reasoning:** "Replacing equals with equals" — valid because pure Haskell functions are referentially transparent.
- **Function Extensionality:** If $\forall x.\; f\; x = g\; x$, then $f = g$ (used at meta-level to prove `map id = id` and `map (g . h) = map g . map h`).
- **List Structural Induction:** Prove base case `P([])`, assume `P(xs)`, prove `P(x:xs)`.
  - Key `reverse (reverse xs) = xs` proof uses 3 lemmas: `ys ++ [] = ys`, `(as ++ bs) ++ cs = as ++ (bs ++ cs)`, and `reverse (xs ++ ys) = reverse ys ++ reverse xs`.
- **Tree Structural Induction:** Prove base case `P(Leaf a)`, assume `P(l)` and `P(r)`, prove `P(Node a l r)` (e.g., `leaves t <= 2^(height t)`).

---

## 9. Evaluation Strategies, Laziness, Lambda Calculus & CEK Machine

### 9.1 Redexes, CBV, CBN & Lazy Evaluation `(W11 L28–L29)`
- **Redex:** Function applied to argument. **Innermost** contains no sub-redex; **outermost** is contained in no redex; **leftmost/rightmost** breaks ties `(W11 L28)`.
- **No reduction under $\lambda$:** Redexes inside `\x -> ...` are **not** reduced until applied; a $\lambda$ expression is a **terminated (suspended/thunked)** value `(W11 L28)`.
- **Call-by-Value (CBV):** Leftmost **innermost** (no reduction under $\lambda$). Evaluates arguments first (C, Java, Python, OCaml). `fst (0, inf)` **diverges** `(W11 L29)`.
- **Call-by-Name (CBN):** Leftmost **outermost** (no reduction under $\lambda$). `fst (0, inf)` **terminates** with `0`, but `replicate 10 (pi^2)` may recompute `pi^2` 10 times `(W11 L29)`.
- **Lazy Evaluation (Haskell) = CBN + Graph Reduction:** Substitutes shared pointers instead of copying arguments; each shared thunk is evaluated **at most once** `(W11 L29)`.
- **Strict application `($!)`:** Forces WHNF (top-level) evaluation of RHS before passing (`(f $! x) y`, `(f x) $! y`) `(W11 L29)`.
- **Infinite streams:** `ones = 1 : ones`, `sieve (p:xs) = p : sieve [x | x <- xs, x `mod` p /= 0]`; consume safely with `head`, `take`, or `takeWhile` (never `filter` alone on monotonic infinite streams!) `(W5 L14, W11 L29)`.

### 9.2 Untyped Lambda Calculus `(W11 L30)`
- **Grammar:** $E ::= x \mid \lambda x \to E \mid E\; E$.
- **Free vs Bound & Closed:** In $\lambda x \to e$, $x$ is bound in $e$; any $y$ outside a $\lambda y \to$ binder is free. No free variables = **closed**.
- **$\alpha$-conversion:** $\lambda x \to e \equiv_\alpha \lambda y \to e[x := y]$ provided $y$ is **not free** in $e$ (prevents variable capture).
- **$\beta$-reduction:** $(\lambda x \to e_1)\; e_2 \longrightarrow e_1[x := e_2]$ (substitute **free** occurrences of $x$).
- **Encodings:**
  - `true` $= \lambda x \to \lambda y \to x$, `false` $= \lambda x \to \lambda y \to y$, `and` $= \lambda p \to \lambda q \to p\; q\; p$, `if` $= \lambda b \to \lambda t \to \lambda f \to b\; t\; f$.
  - Pair $(e_1, e_2) = \lambda v \to v\; e_1\; e_2$, `fst` $= \lambda p \to p\; (\lambda x \to \lambda y \to x)$, `snd` $= \lambda p \to p\; (\lambda x \to \lambda y \to y)$.
- **AST & Naive Substitution Bug:** `data Expr = Var String | Lam String Expr | App Expr Expr`. Naive `subst (Lam x e1) y e = Lam x (subst e1 y e)` breaks when `x == y` (overwrites shadowed bound var) or when `x` appears free in `e` (variable capture).

### 9.3 CEK Machine Semantics `(W12 CEK)`
- **State `(C | E | K)`:** **C**ontrol (expression or value `W`), **E**nvironment (`E`), **K**ontinuation stack (`K`).
- **Grammar:**
  ```text
  W ::= cl(λ x -> e, E)           -- Lexical closure
  F ::= W [-] | [-] e E           -- Evaluation frame
  K ::= [] | F : K                -- Continuation stack
  E ::= [] | update E x W         -- Environment
  ```
- **Transition Rules (R1–R5):**
  1. **R1 (Lookup):** `x | E1 | K  ⟼  λ x -> e | E2 | K` where `lookup x E1 = cl(λ x -> e, E2)` (switches to closure's captured environment — **lexical scoping**).
  2. **R2 (Push arg):** `e1 e2 | E | K  ⟼  e1 | E | ([-] e2 E) : K` (evaluate function `e1` first).
  3. **R3 (Close lambda):** `λ x -> e | E | K  ⟼  cl(λ x -> e, E) | E | K` (capture `E` without entering body `e`).
  4. **R4 (Eval arg):** `W | E1 | ([-] e E2) : K  ⟼  e | E2 | (W [-]) : K` (**CBV**: evaluate argument in `E2`).
  5. **R5 (Apply closure):** `W | E1 | (cl(λ x -> e, E2) [-]) : K  ⟼  e | update E2 x W | K` (bind `x ↦ W` in `E2` and evaluate body `e`).

---

## 10. Functional I/O Actions `(W12 L32)`

- **`IO a`:** Action performing side effects when executed and returning `a`. `main :: IO ()` is the entry point.
- **`<-` vs `let` vs `return` inside `do`:**
  - `name <- getLine`: executes `IO String` and binds result. (`let x = getLine` only aliases the action without running it.)
  - `let upper = map toUpper name`: pure binding inside `do` (no `in` required).
  - `return x`: wraps pure `x` into `IO`; **does NOT exit/halt** a `do` block! (`return ()` serves as a no-op `IO ()` branch.)
- **Control & sequencing combinators (`Control.Monad`):**
  - `when cond action` — executes `action` iff `cond` is `True`, else `return ()`.
  - `sequence :: Monad m => [m a] -> m [a]` — runs list of actions sequentially, collects results.
  - `mapM :: Monad m => (a -> m b) -> [a] -> m [b]` / `mapM_` (discards results, returns `()`).
  - `forM :: Monad m => [a] -> (a -> m b) -> m [b]` (list before action function).
  - `forever action` — repeats `action` indefinitely (e.g., REPL/echo loop).

---

## 11. Sample Question Paper Patterns & Exam Strategy `(Sample Q1–Q10)`

- **Format:** **150 mins**, **closed-book**, lab computer only; **10 compulsory questions x `[10]` marks = 100**.
- **Submission:** Single `.docx` or `.txt` containing **BOTH clean `.hs` code AND GHCi execution outputs** for every question, clearly numbered.
- **Blueprint of Q1–Q10:**
  - **Q1:** Polymorphic `quicksort` & `quicksortDesc` (`Ord a => [a] -> [a]`) + `main` printing both on a 10-element list.
  - **Q2:** Interactive `IO` + guards/`if` (read score, print scholarship %).
  - **Q3:** Custom `data User`, `map`, and pattern matching (`"Mr."`/`"Ms."` prefix by age).
  - **Q4:** List/String recursion + pattern matching (detect palindromes in a list of strings).
  - **Q5:** Basic `Int` recursion (`reverseCount :: Int -> Int`, sum $n$ down to $0$).
  - **Q6:** Multi-argument recursion + guards (`euclid :: Int -> Int -> Int` GCD by subtraction).
  - **Q7:** Polymorphic HOF (`altMap :: (a -> b) -> (a -> b) -> [a] -> [b]`).
  - **Q8:** Recursive Tree ADT (`data Tree a = Leaf a | Node (Tree a) (Tree a)`) + `balanced :: Tree a -> Bool`.
  - **Q9 (10%):** **Indexed Graphs (`Data.Graph`)** — nodes `0..500`, even $N < 500 \to N+1$, odd $N \to N \text{ `div` } 5$, `isReachable :: Int -> Int -> Bool`.
  - **Q10 (10%):** **Cyclic Dependency Graphs (Tying the Knot)** — same `0..500` graph constructed via lazy cyclic references + cycle-safe `isReachable`.
- **High-Yield Exam Checklist:**
  - Always test in GHCi with `:set -Wall` to catch non-exhaustive patterns and unused/shadowed bindings.
  - Note: Although the sample paper spans Weeks 1–9 (Q1–Q10), **Weeks 10–12** (Inductive FGL graphs, Applicatives, Equational Reasoning/Induction, CBV/CBN/Laziness/`$!`, Lambda Calculus, CEK R1–R5, I/O combinators, Monoids/`Data.Ix`) are part of the taught curriculum and fair game for the exam.
