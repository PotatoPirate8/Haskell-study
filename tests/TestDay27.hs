module Main where

import Day27
import TestUtil

main :: IO ()
main = do
  let cycGr :: Gr Char ()
      cycGr = ([], 1, 'a', [])
           :& ([((), 1)], 2, 'b', [])
           :& ([((), 2)], 3, 'c', [((), 1)])
           :& GEmpty
  runSuite "Day27"
    [ "deleteSubtree" ~: deleteSubtree (Node (2 :: Int) Empty Empty, [LeftCrumb 1 Empty])
                         == Just (Node 1 Empty Empty, [])
    , "hasPathInd ok" ~: hasPathInd 1 3 cycGr
    , "hasPathInd no" ~: not (hasPathInd 1 99 cycGr)
    , "subst nested"  ~: subst "x" (App (Var "y") (Var "z")) (Lam "y" (Lam "z" (App (App (Var "x") (Var "y")) (Var "z"))))
                         == Lam "y1" (Lam "z1" (App (App (App (Var "y") (Var "z")) (Var "y1")) (Var "z1")))
    , "filterCPS"     ~: filterCPS even [1..6 :: Int] id == [2,4,6]
    , "pNest"         ~: parse pNest "[1, [2, 3], []]"
                         == [(NList [NInt 1, NList [NInt 2, NInt 3], NList []], "")]
    ]
