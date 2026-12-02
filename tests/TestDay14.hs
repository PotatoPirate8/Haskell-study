module Main where

import Day14
import TestUtil

main :: IO ()
main = do
  let t = Node (1 :: Int) (Node 2 Empty Empty) (Node 3 Empty (Node 4 Empty Empty))
  runSuite "Day14"
    [ "prop_appAssoc"      ~: prop_appAssoc [1,2 :: Int] [3] [4,5]
    , "prop_mapFusion"     ~: prop_mapFusion (+1) (*2) [1,2,3,4 :: Int]
    , "prop_mirrorMirror"  ~: prop_mirrorMirror t && prop_mirrorMirror (Empty :: Tree Int)
    , "prop_sizeMirror"    ~: prop_sizeMirror t
    , "prop_inorderMirror" ~: prop_inorderMirror t
    , "prop_revAcc"        ~: prop_revAcc [1,2,3,4 :: Int] && prop_revAcc ([] :: [Int])
    ]
