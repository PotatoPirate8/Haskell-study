module Main where

import Day07
import TestUtil

main :: IO ()
main = do
  let t = foldr insertBST Empty [4,2,6,1,3,5,7 :: Int]
      badBST = Node (5 :: Int) (Node 3 Empty (Node 9 Empty Empty)) Empty
  runSuite "Day07"
    [ "pretty Bool"     ~: pretty True == "True" && pretty False == "False"
    , "pretty list"     ~: not (null (pretty [True, False]))
    , "pretty Tree"     ~: not (null (pretty (Node True Empty Empty)))
    , "elemBST hit"     ~: elemBST 5 t
    , "elemBST miss"    ~: not (elemBST 99 t)
    , "isBST valid"     ~: isBST t && isBST (Empty :: Tree Int)
    , "isBST deepTrap"  ~: not (isBST badBST)
    , "balanced"        ~: balanced (balance [1..7 :: Int])
    , "leaves"          ~: leaves (balance [1..5 :: Int]) == 5
    , "countRose"       ~: countRose (Rose (1 :: Int) [Rose 2 [], Rose 3 []]) == 3
    , "depthRose"       ~: depthRose (Rose (1 :: Int) [Rose 2 [Rose 4 []]]) == 3
    ]
