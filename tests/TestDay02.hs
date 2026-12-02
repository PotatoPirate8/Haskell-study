module Main where

import Day02
import TestUtil

main :: IO ()
main = runSuite "Day02"
  [ "safetailCond empty"   ~: safetailCond ([] :: [Int]) == []
  , "safetailCond list"    ~: safetailCond [1,2,3 :: Int] == [2,3]
  , "safetailGuard empty"  ~: safetailGuard ([] :: [Int]) == []
  , "safetailGuard list"   ~: safetailGuard [1,2,3 :: Int] == [2,3]
  , "safetailPat empty"    ~: safetailPat ([] :: [Int]) == []
  , "safetailPat list"     ~: safetailPat [1,2,3 :: Int] == [2,3]
  , "halve even"           ~: halve [1..6 :: Int] == ([1,2,3], [4,5,6])
  , "halve empty"          ~: halve ([] :: [Int]) == ([], [])
  , "thirdHT"              ~: thirdHT [10,20,30,40 :: Int] == 30
  , "thirdIdx"             ~: thirdIdx [10,20,30,40 :: Int] == 30
  , "thirdPat"             ~: thirdPat [10,20,30,40 :: Int] == 30
  , "mult"                 ~: mult 2 3 4 == 24
  , "applyTwice num"       ~: applyTwice (*2) (5 :: Int) == 20
  , "applyTwice rev"       ~: applyTwice reverse [1,2,3 :: Int] == [1,2,3]
  , "compose"              ~: compose (+1) (*2) (5 :: Int) == 11
  ]
