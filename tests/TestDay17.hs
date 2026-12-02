module Main where

import Day17
import TestUtil

main :: IO ()
main = do
  let g = [('A',['B']), ('B',['C']), ('C',['A']), ('D',['E']), ('E',[])]
  runSuite "Day17"
    [ "reachable cyc" ~: reachable g 'A' == "ABC"
    , "hamming 12"    ~: take 12 hamming == [1,2,3,4,5,6,8,9,10,12,15,16]
    , "pascal 5"      ~: take 5 pascal == [[1],[1,1],[1,2,1],[1,3,3,1],[1,4,6,4,1]]
    ]
