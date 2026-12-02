module Main where

import Day23
import TestUtil

main :: IO ()
main = runSuite "Day23"
  [ "example"        ~: example [1,3 :: Int] [2,4] == [(1,2),(1,4),(3,4)]
  , "relabel"        ~: runState (relabel (Node (Leaf 'a') (Node (Leaf 'b') (Leaf 'c')))) 0
                        == (Node (Leaf 0) (Node (Leaf 1) (Leaf 2)), 3)
  , "rightTriangles" ~: (3,4,5) `elem` rightTriangles && (5,12,13) `elem` rightTriangles
  , "Expr subst"     ~: (Add (Var "x") (Val 1) >>= (\v -> if v == "x" then Var "y" else Val 0))
                        == Add (Var "y") (Val 1)
  ]
