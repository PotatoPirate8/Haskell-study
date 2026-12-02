module Main where

import Day26
import TestUtil

main :: IO ()
main = do
  let t = Node (1 :: Int) (Node 2 Empty Empty) (Node 3 Empty Empty)
      g = [('A',['B','C']),('B',['D']),('C',['D']),('D',[])]
      lexE = EApp (ELam "x" (EApp (ELam "f" (EApp (EVar "f") (ELit 5))) (ELam "y" (EVar "x")))) (ELit 1)
  runSuite "Day26"
    [ "rleEncode"       ~: rleEncode "aaabbc" == [('a',3),('b',2),('c',1)]
    , "rleDecode"       ~: rleDecode [('a',3),('b',2),('c',1)] == "aaabbc"
    , "longestStreak"   ~: longestStreak [1,1,2,2,2,3 :: Int] == 3
    , "initsF"          ~: initsF [1,2,3 :: Int] == [[],[1],[1,2],[1,2,3]]
    , "NonEmpty <>"     ~: (NE ('a',"bc") <> NE ('d',"e")) == NE ('a',"bcde")
    , "replaceSubtree"  ~: replaceSubtreeAt "L" (Node 99 Empty Empty) t
                           == Just (Node 1 (Node 99 Empty Empty) (Node 3 Empty Empty))
    , "shortestBFS"     ~: shortestUnweightedPath g 'A' 'D' == Just "ABD"
    , "lookAndSay 5"    ~: take 5 lookAndSay == ["1","11","21","1211","111221"]
    , "parensDepth"     ~: parse parensDepth "(())()" == [(2, "")]
    , "eval closure"    ~: eval [] lexE == Right (VInt 1)
    ]
