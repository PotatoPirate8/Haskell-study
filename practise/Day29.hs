module Day29 where

import Control.Applicative (Alternative(..))

-- Drill 1
newtype Wrap a = Wrap a deriving (Show, Eq)
instance Functor Wrap where fmap = undefined
instance Applicative Wrap where pure = undefined; (<*>) = undefined
instance Monad Wrap where (>>=) = undefined

-- Drill 2
data Tree a = Empty | Node a (Tree a) (Tree a) deriving (Show, Eq)

foldTree :: (a -> b -> b -> b) -> b -> Tree a -> b
foldTree = undefined

inorder :: Tree a -> [a]
inorder = undefined

-- Drill 3
data Crumb a = LeftCrumb a (Tree a) | RightCrumb a (Tree a) deriving (Show, Eq)
type Zipper a = (Tree a, [Crumb a])

goLeft, goRight, goUp :: Zipper a -> Maybe (Zipper a)
goLeft  = undefined
goRight = undefined
goUp    = undefined

-- Drill 4
newtype Parser a = P (String -> [(a, String)])
parse :: Parser a -> String -> [(a, String)]
parse (P p) = p

instance Functor Parser where fmap = undefined
instance Applicative Parser where pure = undefined; (<*>) = undefined
instance Monad Parser where (>>=) = undefined
instance Alternative Parser where empty = undefined; (<|>) = undefined

item :: Parser Char
item = undefined

sat :: (Char -> Bool) -> Parser Char
sat = undefined

-- Drill 5
pairsCond :: Integral a => [a] -> [a] -> [(a, a)]
pairsCond xs ys = do
  x <- xs
  y <- ys
  let s = x + y
  if even s then return (x, y) else []

pairsCond' :: Integral a => [a] -> [a] -> [(a, a)]
pairsCond' = undefined

-- Drill 6
f1 :: a -> [a] -> [a]
f1 = undefined

f2 :: String -> String
f2 = undefined

f3 :: Eq a => [a] -> [a]
f3 = undefined

f4 :: Int -> Int
f4 = undefined
