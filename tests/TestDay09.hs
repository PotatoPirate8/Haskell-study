module Main where

import Day09
import TestUtil

main :: IO ()
main = runSuite "Day09"
  [ "Box fmap"       ~: fmap (+1) (Box (2 :: Int)) == Box 3
  , "LTree id"       ~: fmap id (LNode (LLeaf (1 :: Int)) (LLeaf 2)) == LNode (LLeaf 1) (LLeaf 2)
  , "LTree comp"     ~: fmap ((+1) . (*2)) (LLeaf (3 :: Int)) == (fmap (+1) . fmap (*2)) (LLeaf 3)
  , "Expr fmap"      ~: fmap (+1) (Add (Var (2 :: Int)) (Val 3)) == Add (Var 3) (Val 3)
  , "Result Err"     ~: fmap (+1) (Err "bad" :: Result String Int) == Err "bad"
  , "Result Ok"      ~: fmap (+1) (Ok (4 :: Int) :: Result String Int) == Ok 5
  , "Rose fmap"      ~: fmap (*2) (Rose (1 :: Int) [Rose 2 []]) == Rose 2 [Rose 4 []]
  , "incMaybeList"   ~: incMaybeList (Just [1,2,3]) == Just [2,3,4]
  , "incListTree"    ~: incListTree [Node 1 Empty Empty] == [Node 2 Empty Empty]
  ]
