module Main where

import Data.List (sort)
import Day12
import TestUtil

main :: IO ()
main = do
  let dag  = [('A',['B','C']), ('B',['D']), ('C',['D']), ('D',[])]
      cyc  = [('A',['B']), ('B',['C']), ('C',['A'])]
      wg   = [('A',[('B',1),('C',4)]), ('B',[('C',2),('D',5)]), ('C',[('D',1)]), ('D',[])]
  runSuite "Day12"
    [ "bfs"           ~: bfs dag 'A' == "ABCD"
    , "hasPath true"  ~: hasPath dag 'A' 'D'
    , "hasPath false" ~: not (hasPath dag 'D' 'A')
    , "allPaths"      ~: sort (allPaths dag 'A' 'D') == ["ABD","ACD"]
    , "hasCycle dag"  ~: not (hasCycle dag)
    , "hasCycle cyc"  ~: hasCycle cyc
    , "collectIDs"    ~: sort (map fst (collectIDs cycle4)) == [1,2,3,4]
    , "shortestPath"  ~: shortestPath wg 'A' 'D' == Just (4, "ABCD")
    ]
