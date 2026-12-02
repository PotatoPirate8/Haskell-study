module Main where

import Day29
import TestUtil

main :: IO ()
main = do
  let t = Node (2 :: Int) (Node 1 Empty Empty) (Node 3 Empty Empty)
  runSuite "Day29"
    [ "Wrap monad"    ~: (Wrap (3 :: Int) >>= \x -> pure (x + 4)) == Wrap 7
    , "inorder"       ~: inorder t == [1,2,3]
    , "zipper"        ~: (Just (t, []) >>= goLeft >>= goUp) == Just (t, [])
    , "parser sat"    ~: parse (sat (== 'a')) "abc" == [('a', "bc")]
    , "pairsCond'"    ~: pairsCond' [1..4 :: Int] [1..4] == pairsCond [1..4] [1..4]
    , "f1..f4"        ~: f1 (1 :: Int) [2,3] == [1,2,3] && f2 "5" == "5" && f3 [1,2,1 :: Int] == [1,1] && f4 3 == 8
    ]
