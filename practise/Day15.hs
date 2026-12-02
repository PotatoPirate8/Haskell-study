module Day15 where

data Tree a = Empty | Node a (Tree a) (Tree a) deriving (Show, Eq)

fibs :: [Integer]
fibs = 0 : 1 : zipWith (+) fibs (tail fibs)

primes :: [Int]
primes = sieve [2..]
  where sieve (p:xs) = p : sieve [x | x <- xs, x `mod` p /= 0]
        sieve []     = []

iterate' :: (a -> a) -> a -> [a]
iterate' = undefined

sqroot :: Double -> Double
sqroot = undefined

infTree :: Tree (Int, Int)
infTree = undefined

cutTree :: Int -> Tree a -> Tree a
cutTree = undefined
