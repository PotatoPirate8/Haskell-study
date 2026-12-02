module Main where

import Day05
import TestUtil

main :: IO ()
main = runSuite "Day05"
  [ "compToHOF"     ~: compToHOF (*2) even [1..5 :: Int] == [4,8]
  , "mapF"          ~: mapF (*2) [1,2,3 :: Int] == [2,4,6]
  , "filterF"       ~: filterF even [1..6 :: Int] == [2,4,6]
  , "appendF"       ~: appendF [1,2] [3,4 :: Int] == [1,2,3,4]
  , "reverseR"      ~: reverseR "abc" == "cba"
  , "reverseL"      ~: reverseL "abc" == "cba"
  , "dec2int"       ~: dec2int [2,3,4,5] == 2345
  , "dec2int empty" ~: dec2int [] == 0
  , "int2bin 13"    ~: int2bin 13 == [1,0,1,1]
  , "mapU"          ~: mapU (+1) [1,2,3 :: Int] == [2,3,4]
  , "altMap"        ~: altMap (+10) (+100) [0,1,2,3,4 :: Int] == [10,101,12,103,14]
  , "luhn valid"    ~: luhn [1,7,8,4]
  , "luhn invalid"  ~: not (luhn [4,7,8,3])
  ]
