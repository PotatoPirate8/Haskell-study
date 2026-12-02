module Day28 where

import Control.Applicative (Alternative(..))

-- Q1
caesar :: Int -> String -> String
caesar = undefined

mergeUnique :: Ord a => [a] -> [a] -> [a]
mergeUnique = undefined

-- Q2
data BExpr = BVal Bool | BVar String | Not BExpr | And BExpr BExpr | Or BExpr BExpr
  deriving (Show, Eq)

foldBExpr :: (Bool -> b) -> (String -> b) -> (b -> b) -> (b -> b -> b) -> (b -> b -> b) -> BExpr -> b
foldBExpr = undefined

varsB :: BExpr -> [String]
varsB = undefined

evalB :: [(String, Bool)] -> BExpr -> Maybe Bool
evalB = undefined

-- Q3
data Tree a = Empty | Node a (Tree a) (Tree a) deriving (Show, Eq)

class Invertible a where
  invert :: a -> a

instance Invertible Bool where invert = undefined
instance (Invertible a, Invertible b) => Invertible (a, b) where invert = undefined
instance Invertible a => Invertible (Tree a) where invert = undefined

type AdjGraph a = [(a, [a])]

connectedComponents :: Eq a => AdjGraph a -> [[a]]
connectedComponents = undefined

-- Q4
collatz :: Integer -> [Integer]
collatz = undefined

longestCollatz100 :: Integer
longestCollatz100 = undefined

-- Q5
newtype Parser a = P (String -> [(a, String)])
parse :: Parser a -> String -> [(a, String)]
parse (P p) = p

instance Functor Parser where fmap = undefined
instance Applicative Parser where pure = undefined; (<*>) = undefined
instance Monad Parser where (>>=) = undefined
instance Alternative Parser where empty = undefined; (<|>) = undefined

kvList :: Parser [(String, Int)]
kvList = undefined

newtype State s a = S (s -> (a, s))
runState :: State s a -> s -> (a, s)
runState (S f) = f

instance Functor (State s) where fmap = undefined
instance Applicative (State s) where pure = undefined; (<*>) = undefined
instance Monad (State s) where (>>=) = undefined

numberLines :: [String] -> [(Int, String)]
numberLines = undefined
