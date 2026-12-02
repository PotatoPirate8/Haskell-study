module Day24 where

import Control.Applicative (Alternative(..))

-- Task 1
type Name = String
type Env  = [(Name, Value)]

data Expr
  = Lit Int | Var Name | Add Expr Expr
  | Lam Name Expr | App Expr Expr | Let Name Expr Expr
  | Pair Expr Expr | Fst Expr | Snd Expr
  deriving (Show, Eq)

data Value
  = VInt Int | VClos Name Expr Env | VPair Value Value
  deriving (Show, Eq)

eval :: Env -> Expr -> Either String Value
eval = undefined

-- Task 2
data Tree a = Empty | Node a (Tree a) (Tree a) deriving (Show, Eq)

treeSumCPS :: Tree Int -> (Int -> r) -> r
treeSumCPS = undefined

-- Task 3
newtype Parser a = P (String -> [(a, String)])

parse :: Parser a -> String -> [(a, String)]
parse (P p) = p

instance Functor Parser where fmap = undefined
instance Applicative Parser where pure = undefined; (<*>) = undefined
instance Monad Parser where (>>=) = undefined
instance Alternative Parser where empty = undefined; (<|>) = undefined

data Cmd = AddCmd Int | MulCmd Int deriving (Show, Eq)

pCmds :: Parser [Cmd]
pCmds = undefined

-- Task 4
newtype StackM a = StackM ([Int] -> Either String (a, [Int]))

runStack :: StackM a -> [Int] -> Either String (a, [Int])
runStack (StackM f) = f

instance Functor StackM where fmap = undefined
instance Applicative StackM where pure = undefined; (<*>) = undefined
instance Monad StackM where (>>=) = undefined

push :: Int -> StackM ()
push = undefined

pop :: StackM Int
pop = undefined

addTop :: StackM ()
addTop = undefined
