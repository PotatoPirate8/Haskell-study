module Main where

import Day08
import TestUtil

main :: IO ()
main = do
  let t = Node (1 :: Int) (Node 2 Empty Empty) (Node 3 Empty Empty)
      e = Add (Var "x") (Mul (Val 2) (Val 3))
  runSuite "Day08"
    [ "countNodes"   ~: countNodes t == 3
    , "mirrorTree"   ~: mirrorTree t == Node 1 (Node 3 Empty Empty) (Node 2 Empty Empty)
    , "allTree"      ~: allTree (> 0) t && not (allTree even t)
    , "mapTreeFold"  ~: mapTreeViaFold (*10) t == Node 10 (Node 20 Empty Empty) (Node 30 Empty Empty)
    , "varsIn"       ~: varsIn e == ["x"]
    , "evalExpr"     ~: evalExpr (const 10) e == 16
    , "prettyExpr"   ~: not (null (prettyExpr e))
    , "simplify"     ~: simplify (Add (Val 0) (Mul (Val 1) (Var "x"))) == Var "x"
    , "simplify mul0" ~: simplify (Mul (Add (Val 1) (Val (-1))) (Var "x")) == Val 0
    , "tautology ok" ~: isTautology (Imply (PVar 'A') (PVar 'A'))
    , "tautology no" ~: not (isTautology (Imply (PVar 'A') (PVar 'B')))
    , "sumRose"      ~: sumRose (Rose 1 [Rose 2 [], Rose 3 []]) == 6
    , "flattenRose"  ~: flattenRose (Rose (1 :: Int) [Rose 2 [], Rose 3 []]) == [1,2,3]
    ]
