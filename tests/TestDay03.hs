module Main where

import Day03
import TestUtil

main :: IO ()
main = runSuite "Day03"
  [ "pyths 10"            ~: pyths 10 == [(3,4,5),(4,3,5),(6,8,10),(8,6,10)]
  , "perfects 500"        ~: perfects 500 == [6,28,496]
  , "scalarproduct"       ~: scalarproduct [1,2,3] [4,5,6] == 32
  , "scalarproduct empty" ~: scalarproduct [] [] == 0
  , "strictInc true"      ~: isStrictlyIncreasing [1,2,5,9 :: Int]
  , "strictInc eq"        ~: not (isStrictlyIncreasing [1,2,2,3 :: Int])
  , "strictInc empty"     ~: isStrictlyIncreasing ([] :: [Int])
  , "countDiffs"          ~: countDiffs "cat" "cut" == 1
  , "transpose 2x3"       ~: transpose [[1,2,3],[4,5,6 :: Int]] == [[1,4],[2,5],[3,6]]
  , "transpose empty"     ~: transpose ([] :: [[Int]]) == []
  , "grid 1 2"            ~: grid 1 2 == [(0,0),(0,1),(0,2),(1,0),(1,1),(1,2)]
  , "square 2"            ~: square 2 == [(0,1),(0,2),(1,0),(1,2),(2,0),(2,1)]
  ]
