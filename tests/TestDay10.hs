module Main where

import Day10
import TestUtil

main :: IO ()
main = do
  let t = Node (1 :: Int) (Node 2 (Node 4 Empty Empty) Empty) (Node 3 Empty Empty)
      rz = Rose (1 :: Int) [Rose 2 [], Rose 3 [Rose 4 []]]
  runSuite "Day10"
    [ "listZipper move" ~: (Just (fromListZ [1,2,3 :: Int]) >>= goForward >>= replaceHead 20 >>= goBack >>= Just . toListZ) == Just [1,20,3]
    , "listZipper ins"  ~: toListZ (insertAt 9 (fromListZ [1,2 :: Int])) == [9,1,2]
    , "treeZipper edit" ~: fmap (fst . topMost . modify (*100)) (Just (t, []) >>= goLeft >>= goLeft)
                           == Just (Node 1 (Node 2 (Node 400 Empty Empty) Empty) (Node 3 Empty Empty))
    , "treeZipper root" ~: goUp (t, []) == Nothing
    , "followPath"      ~: fmap fst (followPath [L, L] (t, [])) == Just (Node 4 Empty Empty)
    , "followPath bad"  ~: followPath [L, R, L] (t, []) == Nothing
    , "findNode"        ~: fmap fst (findNode (4 :: Int) t) == Just (Node 4 Empty Empty)
    , "roseZipper"      ~: fmap fst (Just (rz, []) >>= goDownFirst >>= goRightSibling >>= goDownFirst >>= goUpRose >>= goUpRose) == Just rz
    ]
