module Main where

import Data.List (nub, sort)
import Day16
import TestUtil

main :: IO ()
main = runSuite "Day16"
  [ "fv single" ~: sort (nub (freeVarsL (LLam "x" (LApp (LVar "x") (LLam "y" (LApp (LApp (LVar "y") (LVar "x")) (LVar "z"))))))) == ["z"]
  , "fv both"   ~: sort (nub (freeVarsL (LApp (LLam "x" (LApp (LVar "x") (LVar "y"))) (LLam "y" (LApp (LVar "x") (LVar "y")))))) == ["x","y"]
  ]
