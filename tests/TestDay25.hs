module Main where

import Day25
import TestUtil

main :: IO ()
main = runSuite "Day25"
  [ "runEval let"     ~: runEval "let x = 2 + 3 in x * 4" == Right 20
  , "runEval shadow"  ~: runEval "let x = 1 in (let x = 10 in x) + x" == Right 11
  , "runEval unbound" ~: case runEval "x + 1" of Left _ -> True; Right _ -> False
  , "runEval garbage" ~: runEval "1 + 2 extra" == Left "Parse error"
  ]
