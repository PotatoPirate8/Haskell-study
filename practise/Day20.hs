module Day20 where

match :: String -> String -> String
match secret guess = [if c `elem` guess then c else '-' | c <- secret]

myPutStr :: String -> IO ()
myPutStr = undefined

myGetLine :: IO String
myGetLine = undefined

data HangmanState = HState
  { hGuessed :: String
  , hLives   :: Int
  } deriving (Show, Eq)

stepHangman :: String -> String -> HangmanState -> (String, Maybe HangmanState)
stepHangman = undefined

playHangman :: String -> HangmanState -> IO ()
playHangman = undefined

adder :: IO ()
adder = undefined
