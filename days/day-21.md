[← Day 20](day-20.md) | [Index](../README.md) | [Day 22 →](day-22.md)

# Day 21 — Functional I/O (`do`, `<-` vs `let`, `return`, `when`, `mapM_`, `forever`, `forM`)

- **Phase:** 4 — Proofs, Laziness, Lambda Calculus, CEK Machine, I/O & Monoids
- **Syllabus:** Week 12 (Lecture 32)
- **Slides & PDFs:** [Haskell_Lecture_32.pdf](../slides/Week%2012%20Lectures/Haskell_Lecture_32.pdf)
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) (§§6.1–6.2, 10)
- **Target Time:** 1.5–2 hours

---

## 1. Reading Material

- **Course Slides:** [Haskell_Lecture_32.pdf](../slides/Week%2012%20Lectures/Haskell_Lecture_32.pdf) (*I/O Actions*, `do` notation, `<-` vs `let`, `return`, `putStr`, `putChar`, `print`, `sequence`, `when`, `mapM`/`mapM_`, `forever`, `forM`, and file word-count exercise).
- **Supplementary Reading (Optional):**
  - *Learn You a Haskell for Great Good!* (LYAH): Ch. 9 (*Input and Output*).
  - *Programming in Haskell* (Graham Hutton, 2nd ed.): Ch. 10 (*Interactive Programming*).

---

## 2. How It Works

### Pure Values vs. `IO a` Actions
Haskell separates **pure computation** from **side effects** via the type `IO a`:
- An `IO a` value is a **recipe / action** that, when executed by the runtime, performs input/output (terminal, files, etc.) and yields a result of type `a`.
- `main :: IO ()` is the program entry point. `()` (unit) is both the empty tuple type and its single value—used when an action's side effect matters rather than a return value.
- Simply naming an action does **not** run it:
  ```haskell
  let myLine = getLine   -- myLine :: IO String (NOT executed yet!)
  name <- myLine         -- NOW executed, binding the String result to name
  ```

### `do` Notation: `<-` vs `let` vs `return`
Inside a `do` block, every statement is either an `IO` action (optionally bound with `<-`) or a `let` binding, and the **last expression** determines the type of the whole `do` block:

| Construct | Meaning in `do` | Example |
|---|---|---|
| `x <- action` | **Execute** `action :: IO a` and bind its result `x :: a` | `firstName <- getLine` |
| `let x = expr` | **Pure** local binding (no `in` needed inside `do`) | `let big = map toUpper firstName` |
| `action` (no `<-`) | Execute `action` and **discard** its result (typically `IO ()`) | `putStrLn "Hello!"` |
| `return val` | Wrap pure `val :: a` into `IO a` with **no side effect** | `return ()` (no-op `IO ()`) |

> [!WARNING]
> **`return` in Haskell is NOT C/Java/Python `return`!**
> Writing `return "stop"` in the middle of a `do` block does **not** exit the function—it simply produces an `IO String` action whose result `"stop"` is discarded, and execution continues to the next line!

### Recursive I/O Loops & Pure Helpers
Keep business logic **pure** (`String -> String`) and restrict `do` to reading/printing (Lecture 32 Slide 9):
```haskell
import Data.Char (toUpper)

main :: IO ()
main = do
  line <- getLine
  if null line
    then return ()         -- no-op IO () branch so both branches match type IO ()
    else do
      putStrLn $ reverseWords line
      main                 -- tail-recursive I/O loop

reverseWords :: String -> String
reverseWords = unwords . map reverse . words
```

### Core `Prelude` & `Control.Monad` I/O Functions

| Function | Type Signature | Behaviour |
|---|---|---|
| `getLine` | `IO String` | Reads one line from stdin (strips `'\n'`) |
| `getChar` | `IO Char` | Reads a single character from stdin |
| `readLn` | `Read a => IO a` | Reads a line and parses it via `read` (crashes on bad input) |
| `putChar` | `Char -> IO ()` | Prints one character |
| `putStr` | `String -> IO ()` | Prints string without newline (definable recursively via `putChar`) |
| `putStrLn` | `String -> IO ()` | Prints string followed by newline |
| `print` | `Show a => a -> IO ()` | Equivalent to `putStrLn . show` |
| `sequence` | `Monad m => [m a] -> m [a]` | Runs a list of actions in order, collecting results |
| `when` | `Applicative f => Bool -> f () -> f ()` | Runs action iff `True`; otherwise `return ()` (`Control.Monad`) |
| `mapM` | `Monad m => (a -> m b) -> [a] -> m [b]` | Maps `f` over list and sequences actions, returning `[b]` (`Control.Monad`) |
| `mapM_` | `Monad m => (a -> m b) -> [a] -> m ()` | Like `mapM` but discards results, returning `()` (`Control.Monad`) |
| `forM` | `Monad m => [a] -> (a -> m b) -> m [b]` | Like `mapM` with arguments flipped (`forM xs f`) (`Control.Monad`) |
| `forever` | `Applicative f => f a -> f b` | Repeats an action endlessly (`Control.Monad`) |
| `readFile` / `writeFile` | `FilePath -> IO String` / `FilePath -> String -> IO ()` | Read entire file lazily / overwrite file (`Prelude`) |

Example (`putStr` defined recursively from `putChar`, Lecture 32 Slide 12):
```haskell
myPutStr :: String -> IO ()
myPutStr []     = return ()
myPutStr (x:xs) = do
  putChar x
  myPutStr xs
```

### Key Tricks for Today's Practice
- **Both `if/then/else` branches in `do` must return the same `IO` type:** Use `return ()` in the `else` (or `then`) branch when nothing should happen—or replace `if cond then act else return ()` with `when cond act`.
- **Prefer `mapM_` over `mapM` for printing:** `mapM print [1,2,3]` prints `1`, `2`, `3` **and** returns `[(),(),()]` (which GHCi prints at the end!); `mapM_ print [1,2,3]` prints only `1`, `2`, `3` and returns `()`.
- **`forM` shines with multi-line lambdas:** Put the short list first (`forM [1..4] $ \n -> do ...`) so the `do` block sits cleanly at the end without awkward parentheses.
- **`readLn` ambiguity in GHCi / scripts:** Just like `read`, `x <- readLn` needs a concrete type from context (e.g., `x + 1 :: Int`) or an explicit annotation `n <- readLn :: IO Int`.

---

## 3. Practice Questions

> **Starter File:** [Day20.hs](../practise/Day20.hs) | **Run Tests:** `./tests/run_day.sh 20`
> *(Plus self-contained `Control.Monad` & file-I/O drills from Lecture 32 below.)*

0. **Predict Before Running:** Without running GHCi, predict the exact output/type error of:
   - Running:
     ```haskell
     do return "STOP"
        putStrLn "AFTER"
     ```
   - `mapM print [1, 2]` vs `mapM_ print [1, 2]` in GHCi
   - `when False (putStrLn "Hi")`
   - `let x = getLine in putStrLn x`
   <details>
   <summary>Prediction Answers</summary>

   - Prints `AFTER` (`return "STOP"` does **not** exit the `do` block; `"STOP"` is simply discarded).
   - `mapM print [1, 2]` prints `1`, `2`, and then `[(),()]` (its return value); `mapM_ print [1, 2]` prints only `1` and `2` (GHCi suppresses printing `()`).
   - Prints nothing and returns `()`.
   - **Type error!** `x` has type `IO String` (because `let` aliases the action without running it), whereas `putStrLn` expects `String`. Fix: `x <- getLine` inside a `do` block.

   </details>

1. **Direct-Match Stub ([Day20.hs](../practise/Day20.hs)):** Implement `myPutStr`, `myGetLine`, `stepHangman`, `playHangman`, and `adder` so `./tests/run_day.sh 20` passes all automated checks with `-Wall -Werror`.
   - `stepHangman secret guess (HState prev lives)`:
     - Merge `guess` characters not already in `prev` into `combined` (preserve order).
     - Reveal `revealed = match secret combined`.
     - If `'-'` is not in `revealed`, return `(revealed, Nothing)` (won).
     - If `any (\`elem\` secret) guess`, return `(revealed, Just (HState combined lives))` (hit, lives unchanged).
     - Else if `lives <= 1`, return `(revealed, Nothing)` (lost); otherwise decrement `lives` by 1.
   - `adder`: ask `"How many numbers? "`, read `n :: Int`, read `n` `Int`s using `sequence` + `replicate`, and print `"The total is " ++ show (sum nums)`.

2. **Interactive `reverseWords` & `when` Guard (Lecture 32):** Write a `do` action `secretEcho :: IO ()` that prompts `"Command: "`, reads `line <- getLine`:
   - If `line == "QUIT"`, prints `"Bye!"` and stops (hint: do not recurse).
   - Uses `when (line == "SWORDFISH")` to print `"Access granted!"`.
   - Otherwise prints `reverseWords line` (`unwords . map reverse . words`) and recurses.

3. **`forM` & `mapM_` Survey (Lecture 32):** Write `askColors :: IO ()` using `forM [1..4 :: Int]` to prompt `"Which color do you associate with number <n>?"`, collect the 4 answers into `colors :: [String]`, then print `"Your colors:"` followed by each color using `mapM_ putStrLn colors`.

4. **File Word-Count Exercise (Lecture 32 Slide 20):** Write `countWordsInFile :: FilePath -> FilePath -> IO ()` that reads `inFile` with `readFile`, counts words via `length (words contents)`, and writes `"Word count: <n>\n"` to `outFile` with `writeFile`.

5. **Debug the Error:** Load this broken code into GHCi with `:set -Wall` and fix all 4 bugs:
   ```haskell
   import Control.Monad (when)

   brokenIO :: IO ()
   brokenIO = do
     let line = getLine
     let upper = map toUpper line in putStrLn upper
     if line == "secret"
       then putStrLn "Unlocked"
     forM_ (\x -> print x) [1, 2, 3 :: Int]
   ```

- **Edge Cases to Test:**
  - `myPutStr ""` returns `()` without printing; `myGetLine` on an immediate newline returns `""`.
  - `stepHangman "hi" "hi" (HState "" 6)` returns `("hi", Nothing)` (win); `stepHangman "haskell" "z" (HState "a" 1)` returns `("-a-----", Nothing)` (lose on last life).
  - `adder` with `n = 0` prints `"The total is 0"`.
  - `countWordsInFile` on an empty file writes `"Word count: 0\n"`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
:l practise/Day20.hs
> myPutStr "hello\n"
hello
> match "haskell" "ask"
"-ask---"
> stepHangman "haskell" "a" (HState "" 6)
("-a-----",Just (HState {hGuessed = "a", hLives = 6}))
> stepHangman "haskell" "z" (HState "a" 1)
("-a-----",Nothing)
```

And from the shell:
```bash
./tests/run_day.sh 20
```

</details>

<details>
<summary>Solutions</summary>

1. **`practise/Day20.hs`:**
   ```haskell
   myPutStr :: String -> IO ()
   myPutStr []     = return ()
   myPutStr (x:xs) = do
     putChar x
     myPutStr xs

   myGetLine :: IO String
   myGetLine = do
     c <- getChar
     if c == '\n'
       then return []
       else do
         cs <- myGetLine
         return (c : cs)

   stepHangman :: String -> String -> HangmanState -> (String, Maybe HangmanState)
   stepHangman secret guess (HState prev lives)
     | '-' `notElem` revealed = (revealed, Nothing)
     | newHit                 = (revealed, Just (HState combined lives))
     | lives <= 1             = (revealed, Nothing)
     | otherwise              = (revealed, Just (HState combined (lives - 1)))
     where
       combined = prev ++ [c | c <- guess, c `notElem` prev]
       revealed = match secret combined
       newHit   = any (`elem` secret) guess

   playHangman :: String -> HangmanState -> IO ()
   playHangman secret st = do
     putStrLn $ "Word: " ++ match secret (hGuessed st) ++ " | Lives: " ++ show (hLives st)
     putStr "Guess: "
     g <- getLine
     case stepHangman secret g st of
       (word, Nothing)
         | '-' `notElem` word -> putStrLn $ "You won! Word: " ++ word
         | otherwise          -> putStrLn $ "Game over! Word was: " ++ secret
       (_, Just nextSt) -> playHangman secret nextSt

   adder :: IO ()
   adder = do
     putStr "How many numbers? "
     n <- readLn :: IO Int
     nums <- sequence (replicate n (readLn :: IO Int))
     putStrLn $ "The total is " ++ show (sum nums)
   ```

2. **`secretEcho`:**
   ```haskell
   import Control.Monad (when)

   reverseWords :: String -> String
   reverseWords = unwords . map reverse . words

   secretEcho :: IO ()
   secretEcho = do
     putStr "Command: "
     line <- getLine
     if line == "QUIT"
       then putStrLn "Bye!"
       else do
         when (line == "SWORDFISH") $ putStrLn "Access granted!"
         putStrLn (reverseWords line)
         secretEcho
   ```

3. **`askColors`:**
   ```haskell
   import Control.Monad (forM)

   askColors :: IO ()
   askColors = do
     colors <- forM [1..4 :: Int] $ \a -> do
       putStrLn $ "Which color do you associate with number " ++ show a ++ "?"
       getLine
     putStrLn "Your colors:"
     mapM_ putStrLn colors
   ```

4. **`countWordsInFile`:**
   ```haskell
   countWordsInFile :: FilePath -> FilePath -> IO ()
   countWordsInFile inFile outFile = do
     contents <- readFile inFile
     let wc = length (words contents)
     writeFile outFile ("Word count: " ++ show wc ++ "\n")
   ```

5. **Debug the Error (Fixed):**
   - Bug 1: Missing `import Data.Char (toUpper)` and `forM_` in `import Control.Monad (when, forM_)`.
   - Bug 2: `let line = getLine` binds an `IO String` instead of executing it; use `line <- getLine`.
   - Bug 3: `if` without `else` in Haskell is invalid; add `else return ()` (or use `when (line == "secret") (putStrLn "Unlocked")`), and inside `do` write `let upper = map toUpper line` without `in` (or keep `let ... in ...` on its own expression).
   - Bug 4: `forM_` takes the list **first** and the function **second** (`forM_ [1, 2, 3 :: Int] print`), or use `mapM_`.

   ```haskell
   import Control.Monad (when, forM_)
   import Data.Char (toUpper)

   fixedIO :: IO ()
   fixedIO = do
     line <- getLine
     let upper = map toUpper line
     putStrLn upper
     when (line == "secret") $ putStrLn "Unlocked"
     forM_ [1, 2, 3 :: Int] print
   ```

</details>
