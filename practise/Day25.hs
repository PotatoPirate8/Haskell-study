module Day25 where

import Control.Applicative (Alternative(..))

data Expr
  = Lit Int
  | Var String
  | Add Expr Expr
  | Mul Expr Expr
  | Let String Expr Expr
  deriving (Show, Eq)

newtype Parser a = P (String -> [(a, String)])

parse :: Parser a -> String -> [(a, String)]
parse (P p) = p

instance Functor Parser where fmap = undefined
instance Applicative Parser where pure = undefined; (<*>) = undefined
instance Monad Parser where (>>=) = undefined
instance Alternative Parser where empty = undefined; (<|>) = undefined

pExpr :: Parser Expr
pExpr = undefined

eval :: [(String, Int)] -> Expr -> Either String Int
eval = undefined

runEval :: String -> Either String Int
runEval = undefined

repl :: IO ()
repl = undefined
