module Main where

import Day04
import TestUtil

main :: IO ()
main = runSuite "Day04"
  [ "myAnd true"        ~: myAnd [True, True]
  , "myAnd empty"       ~: myAnd []
  , "myAnd false"       ~: not (myAnd [True, False, True])
  , "myConcat"          ~: myConcat [[1,2],[],[3 :: Int]] == [1,2,3]
  , "myReplicate"       ~: myReplicate 3 'a' == "aaa"
  , "myReplicate neg"   ~: myReplicate (-2) 'a' == ""
  , "myIndex"           ~: myIndex "abc" 1 == 'b'
  , "myElem true"       ~: myElem 'b' "abc"
  , "myElem false"      ~: not (myElem 'z' "abc")
  , "merge"             ~: merge [1,4,5 :: Int] [2,3,6] == [1..6]
  , "msort"             ~: msort [5,2,9,1,5,6 :: Int] == [1,2,5,5,6,9]
  , "msort empty"       ~: msort ([] :: [Int]) == []
  , "factTR 0"          ~: factTR 0 == 1
  , "factTR 5"          ~: factTR 5 == 120
  , "reverseTR"         ~: reverseTR "haskell" == "lleksah"
  , "fibTR 50"          ~: fibTR 50 == 12586269025
  , "maxListTR empty"   ~: maxListTR ([] :: [Int]) == Nothing
  , "maxListTR list"    ~: maxListTR [3,9,2 :: Int] == Just 9
  , "myEven 4"          ~: myEven 4 && not (myEven 5)
  , "myOdd 5"           ~: myOdd 5 && not (myOdd 4)
  ]
