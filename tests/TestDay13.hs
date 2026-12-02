module Main where

import Data.List (sort)
import Day13
import TestUtil

main :: IO ()
main = do
  let cycleGr :: Gr Char ()
      cycleGr = ([], 1, 'a', [])
             :& ([((), 1)], 2, 'b', [])
             :& ([((), 2)], 3, 'c', [((), 1)])
             :& Empty
  runSuite "Day13"
    [ "isEmpty"  ~: isEmpty (Empty :: Gr Char ()) && not (isEmpty cycleGr)
    , "nodes"    ~: sort (nodes cycleGr) == [1,2,3]
    , "dfsInd"   ~: dfsInd [1] cycleGr == [1,2,3]
    , "bfsInd"   ~: bfsInd [1] cycleGr == [1,2,3]
    , "grev deg" ~: outdeg 1 (grev cycleGr) == indeg 1 cycleGr
    , "match no" ~: fst (match 99 cycleGr) == Nothing
    ]
