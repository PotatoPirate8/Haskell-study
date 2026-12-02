module Day07 where

data Tree a  = Empty | Node a (Tree a) (Tree a) deriving (Show, Eq)
data LTree a = LLeaf a | LNode (LTree a) (LTree a) deriving (Show, Eq)
data Rose a  = Rose a [Rose a] deriving (Show, Eq)

class Pretty a where
  pretty :: a -> String

instance Pretty Bool where
  pretty = undefined

instance Pretty a => Pretty [a] where
  pretty = undefined

instance Pretty a => Pretty (Tree a) where
  pretty = undefined

insertBST :: Ord a => a -> Tree a -> Tree a
insertBST = undefined

elemBST :: Ord a => a -> Tree a -> Bool
elemBST = undefined

isBST :: Ord a => Tree a -> Bool
isBST = undefined

leaves :: LTree a -> Int
leaves = undefined

balanced :: LTree a -> Bool
balanced = undefined

balance :: [a] -> LTree a
balance = undefined

countRose :: Rose a -> Int
countRose = undefined

depthRose :: Rose a -> Int
depthRose = undefined
