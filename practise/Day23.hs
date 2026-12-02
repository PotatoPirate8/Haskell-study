module Day23 where

example :: Ord a => [a] -> [a] -> [(a, a)]
example = undefined

newtype State s a = S (s -> (a, s))

runState :: State s a -> s -> (a, s)
runState (S f) = f

instance Functor (State s) where
  fmap g (S f) = S (\s -> let (a, s') = f s in (g a, s'))

instance Applicative (State s) where
  pure x = S (\s -> (x, s))
  S fg <*> S fx = S (\s -> let (g, s1) = fg s; (x, s2) = fx s1 in (g x, s2))

instance Monad (State s) where
  S fx >>= k = S (\s -> let (a, s1) = fx s in runState (k a) s1)

get :: State s s
get = S (\s -> (s, s))

put :: s -> State s ()
put s' = S (\_ -> ((), s'))

data Tree a = Leaf a | Node (Tree a) (Tree a) deriving (Show, Eq)

fresh :: State Int Int
fresh = undefined

relabel :: Tree a -> State Int (Tree Int)
relabel = undefined

rightTriangles :: [(Int, Int, Int)]
rightTriangles = undefined

data Expr a = Var a | Val Int | Add (Expr a) (Expr a) deriving (Show, Eq)

instance Functor Expr where
  fmap = undefined

instance Applicative Expr where
  pure  = undefined
  (<*>) = undefined

instance Monad Expr where
  (>>=) = undefined
