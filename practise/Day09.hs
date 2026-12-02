module Day09 where

data Box a = Box a deriving (Show, Eq)
instance Functor Box where
  fmap = undefined

data LTree a = LLeaf a | LNode (LTree a) (LTree a) deriving (Show, Eq)
instance Functor LTree where
  fmap = undefined

data Expr a = Val Int | Var a | Add (Expr a) (Expr a) deriving (Show, Eq)
instance Functor Expr where
  fmap = undefined

data Result e a = Err e | Ok a deriving (Show, Eq)
instance Functor (Result e) where
  fmap = undefined

data Rose a = Rose a [Rose a] deriving (Show, Eq)
instance Functor Rose where
  fmap = undefined

data Tree a = Empty | Node a (Tree a) (Tree a) deriving (Show, Eq)
instance Functor Tree where
  fmap _ Empty        = Empty
  fmap f (Node x l r) = Node (f x) (fmap f l) (fmap f r)

incMaybeList :: Maybe [Int] -> Maybe [Int]
incMaybeList = undefined

incListTree :: [Tree Int] -> [Tree Int]
incListTree = undefined
