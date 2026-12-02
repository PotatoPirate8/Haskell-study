[← Previous: Day 19](day-19.md) | [Index](../README.md) | [Next: Day 21 →](day-21.md)

# Day 20 — I/O in Haskell & Hangman Game

- **Phase:** 4 — Interpreters, I/O, Parsing, Applicatives & Monads
- **Syllabus:** Week 9 (Lectures 25–27, Lab 17–18)
- **Topics:** I/O in Haskell, Hangman Game
- **Target Time:** 1.5–2 hours

---

## 1. Reading Material

- **Course Notes:** Week 9 Lectures 25–27 (I/O in Haskell, Hangman Game) & Lab 17–18 (*I/O and Parsing in Haskell*).
- **Supplementary Reading (Optional):**
  - *Programming in Haskell* (Hutton): Ch. 10 (Interactive Programming — includes the exact Hangman walkthrough!).
  - *Learn You a Haskell*: Ch. 9 (*Input and Output*).

---

## 2. How It Works

### Purity + Side Effects via `IO a`
An expression of type `IO a` is **not** the result `a`; it is a **description (recipe) of an interactive action** that, when executed by the runtime (starting from `main :: IO ()`), interacts with the world and returns a value of type `a`.

Key primitives:
- `getChar :: IO Char`
- `getLine :: IO String`
- `putChar :: Char -> IO ()`
- `putStr :: String -> IO ()`
- `putStrLn :: String -> IO ()`
- `return :: a -> IO a` (wraps a pure value into a no-op `IO` action—**does NOT exit a function like in C/Java!**)

### `do`-Notation & Mixing Pure Logic with `IO`
```haskell
strlen :: IO ()
strlen = do
  putStr "Enter a string: "
  xs <- getLine            -- <- executes the IO action and binds the String
  let n = length xs        -- let binds a pure value (no <- !)
  putStrLn ("Length: " ++ show n)
```
**Best architecture for interactive programs (like Hangman):** Keep almost all logic **pure** (`matchWord :: String -> String -> String`), and keep `IO` thin at the top!

```haskell
import System.IO (hSetEcho, stdin)

-- Pure game logic (easy to test in GHCi!)
match :: String -> String -> String
match secret guess = [if c `elem` guess then c else '-' | c <- secret]

-- Secret input without echoing characters
getCh :: IO Char
getCh = do
  hSetEcho stdin False
  c <- getChar
  hSetEcho stdin True
  return c

sgetLine :: IO String
sgetLine = do
  x <- getCh
  if x == '\n'
    then putChar '\n' >> return []
    else putChar '-' >> (x :) <$> sgetLine

play :: String -> IO ()
play secret = do
  putStr "? "
  guess <- getLine
  if guess == secret
    then putStrLn "You got it!"
    else do
      putStrLn (match secret guess)
      play secret
```

### Common Pitfalls
- **Using `=` instead of `<-` for `IO` actions (or vice versa):** `x <- getLine` extracts `String` from `IO String`. Writing `let x = getLine` binds `x :: IO String`, not `String`.
- **Thinking `return x` exits early:** In `do putStrLn "a"; return (); putStrLn "b"`, `"b"` **still prints**! `return ()` is just an action producing `()`.
- **Buffering in terminal:** `putStr "Prompt: "` before `getLine` may buffer without flushing unless `hSetBuffering stdout NoBuffering` or `hFlush stdout` is called (`System.IO`).

### Key Tricks for Today's Practice
- **`sequence_` over `IO` lists:** `map putChar s` produces `[IO ()]`; `sequence_` executes them in order and discards `[()]` to yield `IO ()`.
- **Recursive `myGetLine`:** Read one `c <- getChar`; if `c == '\n'` return `""`, otherwise `(c :) <$> myGetLine` (or bind `rest <- myGetLine` and `return (c : rest)`).
- **Separate pure game state from `IO`:** Put `HangmanState` and `stepHangman :: String -> String -> HangmanState -> (String, Maybe HangmanState)` in pure code—when `stepHangman` returns `Nothing`, the game loop ends cleanly, and you can unit-test every transition in GHCi without typing input!
- **Reading `n` numbers cleanly (`adder`):** `replicateM n readLn :: IO [Int]` executes `readLn` `n` times and collects all inputs into a list so `sum` does the rest!

---

## 3. Practice Questions

> **Starter File:** [Day20.hs](../practise/Day20.hs) | **Run Tests:** `./tests/run_day.sh 20`

0. **Predict Before Running:**
   - What does `do { putStr "A"; return (); putStrLn "B" }` print?
   - What is the type of `let x = getLine` inside a `do` block?
   <details>
   <summary>Prediction Answers</summary>

   - `"AB"` (`return ()` does **not** exit a `do` block early!).
   - `x :: IO String` (you need `x <- getLine` to bind `x :: String`).

   </details>

1. **Basic `IO` Primitives:**
   - Implement `myPutStr :: String -> IO ()` using `sequence_` and `map putChar`.
   - Implement `myGetLine :: IO String` recursively using `getChar`.
2. **Hangman Enhancements:**
   - Modify `play` above to track: (a) **accumulated guessed letters** across turns, and (b) **remaining lives** (e.g., 6 wrong guesses before `"Game over"`), keeping the state transition pure!
3. **Interactive Adder / Guess-the-Number:**
   - Write `adder :: IO ()` that reads `n :: Int`, reads `n` numbers one per line, and prints their sum (`readLn :: Read a => IO a` or `read <$> getLine`).
4. **Testing Pure vs `IO`:** Write unit assertions in GHCi for `match` and your updated pure `stepHangman` function, then play one round via `main`.
5. **Debug the Broken Code:** Fix the `IO` binding error and `sequence_` return-type mistake:
   ```haskell
   badPutStr s = sequence (map putChar s)  -- what is its type?
   badEcho = do
     let line = getLine
     putStrLn line
   ```
   <details>
   <summary>Debug Fix</summary>

   - `sequence (map putChar s)` has type `IO [()]`, not `IO ()`; use `sequence_` (or recursion returning `return ()`).
   - `let line = getLine` binds `line :: IO String`, failing on `putStrLn line`; use `line <- getLine`.

   </details>

- **Edge Cases to Test:** Guessing the full secret word directly, losing on the final life (`lives == 1`), and `myPutStr ""` printing nothing cleanly.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> match "haskell" "ask"
"-ask---"
> match "haskell" "haskell"
"haskell"
```

</details>

<details>
<summary>Solutions</summary>

1. **Basic `IO` Primitives:**
   ```haskell
   myPutStr :: String -> IO ()
   myPutStr = sequence_ . map putChar

   myGetLine :: IO String
   myGetLine = do
     c <- getChar
     if c == '\n'
       then return []
       else (c :) <$> myGetLine
   ```
2. **Hangman Enhancements (Pure State + Thin `IO`):**
   ```haskell
   data HangmanState = HState
     { hGuessed :: String
     , hLives   :: Int
     } deriving (Show, Eq)

   stepHangman :: String -> String -> HangmanState -> (String, Maybe HangmanState)
   stepHangman secret guess st@(HState guessed lives)
     | guess == secret = ("You got it!", Nothing)
     | length guess == 1 && head guess `elem` secret =
         let g' = head guess : guessed
             masked = match secret g'
         in if masked == secret
              then (masked ++ "\nYou got it!", Nothing)
              else (masked, Just (HState g' lives))
     | otherwise =
         let lives' = lives - 1
             g' = guess ++ guessed
         in if lives' <= 0
              then ("Game over! Word was: " ++ secret, Nothing)
              else (match secret g' ++ " (lives left: " ++ show lives' ++ ")", Just (st { hGuessed = g', hLives = lives' }))

   playHangman :: String -> HangmanState -> IO ()
   playHangman secret st = do
     putStr "? "
     guess <- getLine
     let (msg, next) = stepHangman secret guess st
     putStrLn msg
     maybe (return ()) (playHangman secret) next
   ```
3. **Interactive Adder:**
   ```haskell
   import Control.Monad (replicateM)

   adder :: IO ()
   adder = do
     putStr "How many numbers? "
     n <- readLn :: IO Int
     nums <- replicateM n (readLn :: IO Int)
     putStrLn ("Total is " ++ show (sum nums))
   ```
4. **Testing Pure vs `IO` in GHCi:**
   ```ghci
   > match "haskell" "ask" == "-ask---"
   True
   > stepHangman "haskell" "a" (HState "" 6)
   ("-a-----",Just (HState {hGuessed = "a", hLives = 6}))
   > stepHangman "haskell" "z" (HState "a" 1)
   ("Game over! Word was: haskell",Nothing)
   ```

**Alternative Solutions (Direct `IO` Recursion, without `sequence_`/`map`/`replicateM`/`sum`):**
```haskell
{-# LANGUAGE BangPatterns #-}

myPutStrRec :: String -> IO ()
myPutStrRec []     = return ()
myPutStrRec (c:cs) = do
  putChar c
  myPutStrRec cs

adderRec :: IO ()
adderRec = do
  putStr "How many numbers? "
  n <- readLn :: IO Int
  total <- readSum n 0
  putStrLn ("Total is " ++ show total)
  where
    readSum :: Int -> Int -> IO Int
    readSum k !acc
      | k <= 0    = return acc
      | otherwise = do
          x <- readLn :: IO Int
          readSum (k - 1) (acc + x)
```

</details>
