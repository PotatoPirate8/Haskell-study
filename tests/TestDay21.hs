module Main where

import Day21
import TestUtil

main :: IO ()
main = runSuite "Day21"
  [ "Box app"       ~: ((+) <$> Box (3 :: Int) <*> Box 4) == Box 7
  , "Result Ok"     ~: ((+) <$> Ok (3 :: Int) <*> Ok 4 :: Result String Int) == Ok 7
  , "Result Err"    ~: ((+) <$> Err "e1" <*> Err "e2" :: Result String Int) == Err "e1"
  , "ZipList id"    ~: (pure id <*> ZipList [1,2,3 :: Int]) == ZipList [1,2,3]
  , "Tree id"       ~: (pure id <*> Node (1 :: Int) (Node 2 Empty Empty) Empty)
                       == Node 1 (Node 2 Empty Empty) Empty
  , "Val accum"     ~: (Valid (,) <*> Invalid ["bad name"] <*> Invalid ["bad age"] :: Val String (String, String))
                       == Invalid ["bad name","bad age"]
  , "mySequenceA 1" ~: mySequenceA [Just (1 :: Int), Just 2, Just 3] == Just [1,2,3]
  , "mySequenceA 2" ~: mySequenceA [Just (1 :: Int), Nothing, Just 3] == Nothing
  ]
