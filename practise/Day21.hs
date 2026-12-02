module Day21 where

data Box a = Box a deriving (Show, Eq)
instance Functor Box where
  fmap = undefined
instance Applicative Box where
  pure  = undefined
  (<*>) = undefined

data Result e a = Err e | Ok a deriving (Show, Eq)
instance Functor (Result e) where
  fmap = undefined
instance Applicative (Result e) where
  pure  = undefined
  (<*>) = undefined

newtype ZipList a = ZipList [a] deriving (Show, Eq)
instance Functor ZipList where
  fmap = undefined
instance Applicative ZipList where
  pure  = undefined
  (<*>) = undefined

data Tree a = Empty | Node a (Tree a) (Tree a) deriving (Show, Eq)
instance Functor Tree where
  fmap = undefined
instance Applicative Tree where
  pure  = undefined
  (<*>) = undefined

data Val err a = Invalid [err] | Valid a deriving (Show, Eq)
instance Functor (Val err) where
  fmap = undefined
instance Applicative (Val err) where
  pure  = undefined
  (<*>) = undefined

mySequenceA :: Applicative f => [f a] -> f [a]
mySequenceA = undefined
