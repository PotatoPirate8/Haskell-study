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

---

## 3. Practice Questions

1. **Basic `IO` Primitives:**
   - Implement `myPutStr :: String -> IO ()` using `sequence_` and `map putChar`.
   - Implement `myGetLine :: IO String` recursively using `getChar`.
2. **Hangman Enhancements:**
   - Modify `play` above to track: (a) **accumulated guessed letters** across turns, and (b) **remaining lives** (e.g., 6 wrong guesses before `"Game over"`), keeping the state transition pure!
3. **Interactive Adder / Guess-the-Number:**
   - Write `adder :: IO ()` that reads `n :: Int`, reads `n` numbers one per line, and prints their sum (`readLn :: Read a => IO a` or `read <$> getLine`).
4. **Testing Pure vs `IO`:** Write unit assertions in GHCi for `match` and your updated pure `stepHangman` function, then play one round via `main`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> match "haskell" "ask"
"-ask---"
> match "haskell" "haskell"
"haskell"
```

</details>
