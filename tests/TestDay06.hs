module Main where

import Day06
import TestUtil

main :: IO ()
main = runSuite "Day06"
  [ "nat mult 3*4" ~: nat2int (multNat (int2nat 3) (int2nat 4)) == 12
  , "nat neg"      ~: int2nat (-5) == Zero
  , "nat add 0"    ~: addNat Zero (Succ Zero) == Succ Zero
  , "evalSafe div0" ~: evalSafe (Div (Val 10) (Add (Val 2) (Val (-2)))) == Left "division by zero"
  , "evalSafe ok"  ~: evalSafe (Div (Val 10) (Val 2)) == Right 5
  , "list roundtrip" ~: fromList (mapList (+1) (appendList (toList [1,2 :: Int]) (toList [3,4]))) == [2,3,4,5]
  , "list empty"   ~: fromList (toList ([] :: [Int])) == []
  , "toFahrenheit" ~: toFahrenheit (C 100) == F 212.0
  ]
