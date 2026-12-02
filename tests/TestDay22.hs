module Main where

import Day22
import TestUtil

main :: IO ()
main = runSuite "Day22"
  [ "expr prec"   ~: parse expr "2 * (3 + 4)" == [(14, "")]
  , "expr left -" ~: parse expr "10 - 3 - 2" == [(5, "")]
  , "expr div"    ~: parse expr "20 / 5 / 2" == [(2, "")]
  , "int neg"     ~: parse int "-123abc" == [(-123, "abc")]
  , "pExpr AST"   ~: parse pExpr "1 + 2 * (3 + 4)"
                     == [(Add (Val 1) (Mul (Val 2) (Add (Val 3) (Val 4))), "")]
  , "intListP"    ~: parse intListP "[1, -2, 3]" == [([1,-2,3], "")]
  , "intListP []" ~: parse intListP "[]" == [([], "")]
  , "kvPairsP"    ~: parse kvPairsP "age=21; score=95" == [([("age",21),("score",95)], "")]
  ]
