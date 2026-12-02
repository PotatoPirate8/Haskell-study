module Day08 where

data Tree a = Empty | Node a (Tree a) (Tree a) deriving (Show, Eq)

foldTree :: (a -> b -> b -> b) -> b -> Tree a -> b
foldTree _ v Empty        = v
foldTree f v (Node x l r) = f x (foldTree f v l) (foldTree f v r)

countNodes :: Tree a -> Int
countNodes = undefined

mirrorTree :: Tree a -> Tree a
mirrorTree = undefined

allTree :: (a -> Bool) -> Tree a -> Bool
allTree = undefined

mapTreeViaFold :: (a -> b) -> Tree a -> Tree b
mapTreeViaFold = undefined

data Expr a = Val Int | Var a | Add (Expr a) (Expr a) | Mul (Expr a) (Expr a)
  deriving (Show, Eq)

foldExpr :: (Int -> b) -> (a -> b) -> (b -> b -> b) -> (b -> b -> b) -> Expr a -> b
foldExpr fVal fVar fAdd fMul = go
  where
    go (Val n)   = fVal n
    go (Var x)   = fVar x
    go (Add l r) = fAdd (go l) (go r)
    go (Mul l r) = fMul (go l) (go r)

varsIn :: Expr a -> [a]
varsIn = undefined

prettyExpr :: Show a => Expr a -> String
prettyExpr = undefined

evalExpr :: (a -> Int) -> Expr a -> Int
evalExpr = undefined

simplify :: Expr a -> Expr a
simplify = undefined

data Prop = Const Bool | PVar Char | Not Prop | And Prop Prop | Imply Prop Prop
  deriving (Show, Eq)

isTautology :: Prop -> Bool
isTautology = undefined

data Rose a = Rose a [Rose a] deriving (Show, Eq)

foldRose :: (a -> [b] -> b) -> Rose a -> b
foldRose = undefined

sumRose :: Rose Int -> Int
sumRose = undefined

flattenRose :: Rose a -> [a]
flattenRose = undefined
