module Main where

import Day20
import TestUtil

main :: IO ()
main = runSuite "Day20"
  [ "match partial" ~: match "haskell" "ask" == "-ask---"
  , "match full"    ~: match "haskell" "haskell" == "haskell"
  , "hangman hit"   ~: stepHangman "haskell" "a" (HState "" 6) == ("-a-----", Just (HState "a" 6))
  , "hangman win"   ~: snd (stepHangman "hi" "hi" (HState "" 6)) == Nothing
  , "hangman lose"  ~: snd (stepHangman "haskell" "z" (HState "a" 1)) == Nothing
  ]
