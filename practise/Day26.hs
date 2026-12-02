module Day26 where

import Control.Applicative (Alternative(..))

-- Q1
rleEncode :: Eq a => [a] -> [(a, Int)]
rleEncode = undefined

rleDecode :: [(a, Int)] -> [a]
rleDecode = undefined

longestStreak :: Eq a => [a] -> Int
longestStreak = undefined

-- Q2
initsF :: [a] -> [[a]]
initsF = undefined

newtype NonEmpty a = NE (a, [a]) deriving (Show, Eq)
instance Functor NonEmpty where fmap = undefined
instance Semigroup (NonEmpty a) where (<>) = undefined

-- Q3
data Tree a = Empty | Node a (Tree a) (Tree a) deriving (Show, Eq)
foldTree :: (a -> b -> b -> b) -> b -> Tree a -> b
foldTree = undefined

instance Functor Tree where fmap = undefined

data Crumb a = LeftCrumb a (Tree a) | RightCrumb a (Tree a) deriving (Show, Eq)
type Zipper a = (Tree a, [Crumb a])

goLeft, goRight, goUp :: Zipper a -> Maybe (Zipper a)
goLeft  = undefined
goRight = undefined
goUp    = undefined

topMost :: Zipper a -> Zipper a
topMost = undefined

replaceSubtreeAt :: [Char] -> Tree a -> Tree a -> Maybe (Tree a)
replaceSubtreeAt = undefined

-- Q4
type Graph a = [(a, [a])]

shortestUnweightedPath :: Eq a => Graph a -> a -> a -> Maybe [a]
shortestUnweightedPath = undefined

lookAndSay :: [String]
lookAndSay = undefined

-- Q6
newtype Parser a = P (String -> [(a, String)])
parse :: Parser a -> String -> [(a, String)]
parse (P p) = p

instance Functor Parser where fmap = undefined
instance Applicative Parser where pure = undefined; (<*>) = undefined
instance Monad Parser where (>>=) = undefined
instance Alternative Parser where empty = undefined; (<|>) = undefined

parensDepth :: Parser Int
parensDepth = undefined

type Env = [(String, Value)]
data Expr = ELit Int | EVar String | ELam String Expr | EApp Expr Expr deriving (Show, Eq)
data Value = VInt Int | VClos String Expr Env deriving (Show, Eq)

eval :: Env -> Expr -> Either String Value
eval = undefined
