module Main where

import Day01
import TestUtil

main :: IO ()
main = runSuite "Day01"
  [ "average basic"       ~: abs (average [1,2,3,4] - 2.5) < 1e-9
  , "average single"      ~: abs (average [7] - 7.0) < 1e-9
  , "lastElem normal"     ~: lastElem [10,20,30 :: Int] == 30
  , "lastElem singleton"  ~: lastElem [42 :: Int] == 42
  , "initList normal"     ~: initList [10,20,30 :: Int] == [10,20]
  , "initList singleton"  ~: initList [10 :: Int] == []
  , "initList empty"      ~: initList ([] :: [Int]) == []
  , "swapPair"            ~: swapPair ('x', 99 :: Int) == (99, 'x')
  , "middleThree normal"  ~: middleThree [1,2,3,4 :: Int] == [2,3]
  , "middleThree len 2"   ~: middleThree [1,2 :: Int] == []
  , "middleThree short"   ~: middleThree [1 :: Int] == []
  , "badDiv"              ~: abs (badDiv [1,2,3,4] - 2.5) < 1e-9
  , "negCheck"            ~: negCheck == (-10)
  ]
