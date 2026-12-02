module Day10 where

type ListZipper a = ([a], [a])

fromListZ :: [a] -> ListZipper a
fromListZ = undefined

toListZ :: ListZipper a -> [a]
toListZ = undefined

goForward :: ListZipper a -> Maybe (ListZipper a)
goForward = undefined

goBack :: ListZipper a -> Maybe (ListZipper a)
goBack = undefined

replaceHead :: a -> ListZipper a -> Maybe (ListZipper a)
replaceHead = undefined

insertAt :: a -> ListZipper a -> ListZipper a
insertAt = undefined

data Tree a = Empty | Node a (Tree a) (Tree a) deriving (Show, Eq)
data Crumb a = LeftCrumb a (Tree a) | RightCrumb a (Tree a) deriving (Show, Eq)
type Breadcrumbs a = [Crumb a]
type Zipper a = (Tree a, Breadcrumbs a)

goLeft :: Zipper a -> Maybe (Zipper a)
goLeft = undefined

goRight :: Zipper a -> Maybe (Zipper a)
goRight = undefined

goUp :: Zipper a -> Maybe (Zipper a)
goUp = undefined

attach :: Tree a -> Zipper a -> Zipper a
attach = undefined

modify :: (a -> a) -> Zipper a -> Zipper a
modify = undefined

topMost :: Zipper a -> Zipper a
topMost = undefined

data Dir = L | R deriving (Show, Eq)

followPath :: [Dir] -> Zipper a -> Maybe (Zipper a)
followPath = undefined

findNode :: Eq a => a -> Tree a -> Maybe (Zipper a)
findNode = undefined

data Rose a = Rose a [Rose a] deriving (Show, Eq)
data RoseCrumb a = RoseCrumb a [Rose a] [Rose a] deriving (Show, Eq)
type RoseZipper a = (Rose a, [RoseCrumb a])

goDownFirst :: RoseZipper a -> Maybe (RoseZipper a)
goDownFirst = undefined

goRightSibling :: RoseZipper a -> Maybe (RoseZipper a)
goRightSibling = undefined

goUpRose :: RoseZipper a -> Maybe (RoseZipper a)
goUpRose = undefined
