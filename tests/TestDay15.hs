module Main where

import Day15
import TestUtil

main :: IO ()
main = runSuite "Day15"
  [ "fibs 10"    ~: take 10 fibs == [0,1,1,2,3,5,8,13,21,34]
  , "primes 8"   ~: take 8 primes == [2,3,5,7,11,13,17,19]
  , "iterate'"   ~: take 5 (iterate' (*2) (1 :: Int)) == [1,2,4,8,16]
  , "sqroot 2"   ~: abs (sqroot 2 - sqrt 2) < 1e-8
  , "sqroot 9"   ~: abs (sqroot 9 - 3.0) < 1e-8
  , "cutTree 0"  ~: cutTree 0 infTree == Empty
  , "cutTree 2"  ~: cutTree 2 infTree == Node (0,0) (Node (1,0) Empty Empty) (Node (0,1) Empty Empty)
  ]
