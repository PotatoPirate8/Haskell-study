module Main where

import Day19
import TestUtil

main :: IO ()
main = do
  let lexTest = Let "x" (Lit 1) (Let "f" (Lam "y" (Add (Var "x") (Var "y"))) (Let "x" (Lit 100) (App (Var "f") (Lit 5))))
      fact5 = LetRec "fact" "n" (IfZero (Var "n") (Lit 1) (Mul (Var "n") (App (Var "fact") (Sub (Var "n") (Lit 1))))) (App (Var "fact") (Lit 5))
  runSuite "Day19"
    [ "lexical scope"   ~: eval [] lexTest == Right (VInt 6)
    , "unbound var"     ~: case eval [] (Var "z") of Left _ -> True; Right _ -> False
    , "letrec fact 5"   ~: eval [] fact5 == Right (VInt 120)
    , "mapCPS"          ~: mapCPS (\x k -> k (x + 1)) [1,2,3 :: Int] id == [2,3,4]
    , "evalCPS fact 5"  ~: evalCPS [] fact5 Right Left == Right (VInt 120)
    , "product zero"    ~: productUntilZeroCPS [2,3,0,99] == 0
    , "product nonzero" ~: productUntilZeroCPS [2,3,4] == 24
    ]
