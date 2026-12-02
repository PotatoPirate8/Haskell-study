module Main where

import Day11
import TestUtil

main :: IO ()
main = do
  let t = Node (1 :: Int) (Node 2 Empty (Node 3 Empty Empty)) Empty
  runSuite "Day11"
    [ "runs"           ~: runs "aaabbc" == ["aaa","bb","c"]
    , "runs empty"     ~: runs "" == []
    , "localMaxima"    ~: localMaxima [2,9,5,6,1 :: Int] == [9,6]
    , "localMax short" ~: localMaxima [1,2 :: Int] == []
    , "countWhereTR"   ~: countWhereTR even [1..6 :: Int] == 3
    , "partitionF"     ~: partitionF even [1..6 :: Int] == ([2,4,6],[1,3,5])
    , "Expr functor"   ~: fmap (++ "!") (Add (Var "x") (Lit 1)) == Add (Var "x!") (Lit 1)
    , "countVars"      ~: countVars (Add (Var "x") (Neg (Var "y"))) == 2
    , "treeToList"     ~: treeToList t == [2,3,1]
    , "hasPathSum hit" ~: hasPathSum 6 t
    , "hasPathSum no"  ~: not (hasPathSum 3 t)
    , "updateAtPath"   ~: updateAtPath "LR" (*10) t == Just (Node 1 (Node 2 Empty (Node 30 Empty Empty)) Empty)
    , "updateAt bad"   ~: updateAtPath "LL" (*10) t == Nothing
    ]
