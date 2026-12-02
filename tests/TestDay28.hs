module Main where

import Data.List (sort)
import Day28
import TestUtil

main :: IO ()
main = runSuite "Day28"
  [ "caesar"        ~: caesar 3 "xyz!" == "abc!"
  , "mergeUnique"   ~: mergeUnique [1,2,4,5 :: Int] [2,3,5,6] == [1,2,3,4,5,6]
  , "varsB"         ~: varsB (And (BVar "p") (Not (BVar "q"))) == ["p","q"]
  , "evalB"         ~: evalB [("p",True),("q",False)] (And (BVar "p") (Not (BVar "q"))) == Just True
  , "invert pair"   ~: invert (True, False) == (False, True)
  , "invert tree"   ~: invert (Node True (Node False Empty Empty) Empty) == Node False Empty (Node True Empty Empty)
  , "components"    ~: sort (map sort (connectedComponents [(1,[2]),(2,[1]),(3,[4]),(4,[3]),(5,[] :: [Int])]))
                       == [[1,2],[3,4],[5]]
  , "collatz 6"     ~: take 8 (collatz 6) == [6,3,10,5,16,8,4,2]
  , "longest 100"   ~: longestCollatz100 == 97
  , "kvList"        ~: parse kvList "x=10, y=20" == [([("x",10),("y",20)], "")]
  , "numberLines"   ~: numberLines ["a","b","c"] == [(1,"a"),(2,"b"),(3,"c")]
  ]
