module Day22 where

import Control.Applicative (Alternative(..))

newtype Parser a = P (String -> [(a, String)])

parse :: Parser a -> String -> [(a, String)]
parse (P p) = p

item :: Parser Char
item = undefined

instance Functor Parser where
  fmap = undefined

instance Applicative Parser where
  pure  = undefined
  (<*>) = undefined

instance Monad Parser where
  (>>=) = undefined

instance Alternative Parser where
  empty = undefined
  (<|>) = undefined

sat :: (Char -> Bool) -> Parser Char
sat = undefined

char :: Char -> Parser Char
char = undefined

string :: String -> Parser String
string = undefined

nat :: Parser Int
nat = undefined

int :: Parser Int
int = undefined

token :: Parser a -> Parser a
token = undefined

chainl1 :: Parser a -> Parser (a -> a -> a) -> Parser a
chainl1 = undefined

expr, term, factor :: Parser Int
expr   = undefined
term   = undefined
factor = undefined

data Expr = Val Int | Add Expr Expr | Mul Expr Expr deriving (Show, Eq)

pExpr :: Parser Expr
pExpr = undefined

intListP :: Parser [Int]
intListP = undefined

kvPairsP :: Parser [(String, Int)]
kvPairsP = undefined
