module Day11 where

runs :: Eq a => [a] -> [[a]]
runs = undefined

localMaxima :: Ord a => [a] -> [a]
localMaxima = undefined

countWhereTR :: (a -> Bool) -> [a] -> Int
countWhereTR = undefined

partitionF :: (a -> Bool) -> [a] -> ([a], [a])
partitionF = undefined

data Expr a = Lit Int | Var a | Add (Expr a) (Expr a) | Neg (Expr a) deriving (Show, Eq)

instance Functor Expr where
  fmap = undefined

foldExpr :: (Int -> b) -> (a -> b) -> (b -> b -> b) -> (b -> b -> b) -> Expr a -> b
foldExpr = undefined

countVars :: Expr a -> Int
countVars = undefined

data Tree a = Empty | Node a (Tree a) (Tree a) deriving (Show, Eq)

foldTree :: (a -> b -> b -> b) -> b -> Tree a -> b
foldTree = undefined

treeToList :: Tree a -> [a]
treeToList = undefined

hasPathSum :: Int -> Tree Int -> Bool
hasPathSum = undefined

data Crumb a = LeftCrumb a (Tree a) | RightCrumb a (Tree a) deriving (Show, Eq)
type Zipper a = (Tree a, [Crumb a])

goLeft :: Zipper a -> Maybe (Zipper a)
goLeft = undefined

goRight :: Zipper a -> Maybe (Zipper a)
goRight = undefined

goUp :: Zipper a -> Maybe (Zipper a)
goUp = undefined

modify :: (a -> a) -> Zipper a -> Zipper a
modify = undefined

topMost :: Zipper a -> Zipper a
topMost = undefined

updateAtPath :: [Char] -> (a -> a) -> Tree a -> Maybe (Tree a)
updateAtPath = undefined
