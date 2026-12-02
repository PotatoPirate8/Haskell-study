module Main where

import Day24
import TestUtil

main :: IO ()
main = runSuite "Day24"
  [ "eval Pair/Fst" ~: eval [] (Fst (Pair (Add (Lit 2) (Lit 3)) (Lit 9))) == Right (VInt 5)
  , "eval Snd err"  ~: case eval [] (Snd (Lit 1)) of Left _ -> True; Right _ -> False
  , "treeSumCPS"    ~: treeSumCPS (Node 1 (Node 2 Empty Empty) (Node 3 Empty Empty)) id == 6
  , "pCmds"         ~: parse pCmds "add 3; mul 2; add 5" == [([AddCmd 3, MulCmd 2, AddCmd 5], "")]
  , "StackM ok"     ~: runStack (push 3 >> push 4 >> addTop >> pop) [] == Right (7, [])
  , "StackM empty"  ~: runStack pop [] == Left "empty stack"
  ]
