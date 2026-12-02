module Main where

import Day18
import TestUtil

main :: IO ()
main = do
  let omega = App (Lam "w" (App (Var "w") (Var "w"))) (Lam "w" (App (Var "w") (Var "w")))
  runSuite "Day18"
    [ "subst capture" ~: subst "x" (Var "y") (Lam "y" (App (Var "x") (Var "y")))
                         == Lam "y1" (App (Var "y") (Var "y1"))
    , "subst shadow"  ~: subst "x" (Var "y") (Lam "x" (Var "x")) == Lam "x" (Var "x")
    , "stepCBN omega" ~: evalSteps stepCBN (App (Lam "x" (Var "z")) omega) == Var "z"
    , "stepNormal"    ~: evalSteps stepNormal (Lam "x" (App (Lam "y" (Var "y")) (Var "x"))) == Lam "x" (Var "x")
    , "traceEval"     ~: length (traceEval 3 stepNormal omega) == 4
    , "church add"    ~: toInt (App (App cAdd cTwo) cThree) == Lit 5
    ]
