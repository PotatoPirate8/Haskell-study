module Day27 where

import Control.Applicative (Alternative(..))

-- Track A
data Tree a = Empty | Node a (Tree a) (Tree a) deriving (Show, Eq)
data Crumb a = LeftCrumb a (Tree a) | RightCrumb a (Tree a) deriving (Show, Eq)
type Zipper a = (Tree a, [Crumb a])

goLeft, goRight, goUp :: Zipper a -> Maybe (Zipper a)
goLeft  = undefined
goRight = undefined
goUp    = undefined

deleteSubtree :: Zipper a -> Maybe (Zipper a)
deleteSubtree = undefined

-- Track B
type Node = Int
type Adj b = [(b, Node)]
type Context a b = (Adj b, Node, a, Adj b)
data Gr a b = GEmpty | Context a b :& Gr a b deriving (Show, Eq)
infixr 5 :&

match :: Node -> Gr a b -> (Maybe (Context a b), Gr a b)
match = undefined

hasPathInd :: Node -> Node -> Gr a b -> Bool
hasPathInd = undefined

-- Track C
type Name = String
data Term = Var Name | Lam Name Term | App Term Term deriving (Show, Eq)

subst :: Name -> Term -> Term -> Term
subst = undefined

filterCPS :: (a -> Bool) -> [a] -> ([a] -> r) -> r
filterCPS = undefined

-- Track D
newtype Parser a = P (String -> [(a, String)])
parse :: Parser a -> String -> [(a, String)]
parse (P p) = p

instance Functor Parser where fmap = undefined
instance Applicative Parser where pure = undefined; (<*>) = undefined
instance Monad Parser where (>>=) = undefined
instance Alternative Parser where empty = undefined; (<|>) = undefined

data Nest = NInt Int | NList [Nest] deriving (Show, Eq)

pNest :: Parser Nest
pNest = undefined
