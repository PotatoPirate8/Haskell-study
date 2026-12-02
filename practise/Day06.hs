module Day06 where

data Nat = Zero | Succ Nat deriving (Show, Eq)

nat2int :: Nat -> Int
nat2int Zero     = 0
nat2int (Succ n) = 1 + nat2int n

int2nat :: Int -> Nat
int2nat = undefined

addNat :: Nat -> Nat -> Nat
addNat = undefined

multNat :: Nat -> Nat -> Nat
multNat = undefined

data Expr = Val Int | Add Expr Expr | Div Expr Expr deriving (Show, Eq)

evalSafe :: Expr -> Either String Int
evalSafe = undefined

data List a = Nil | Cons a (List a) deriving (Show, Eq)

toList :: [a] -> List a
toList = undefined

fromList :: List a -> [a]
fromList = undefined

mapList :: (a -> b) -> List a -> List b
mapList = undefined

appendList :: List a -> List a -> List a
appendList = undefined

newtype Celsius    = C Double deriving (Show, Eq)
newtype Fahrenheit = F Double deriving (Show, Eq)

toFahrenheit :: Celsius -> Fahrenheit
toFahrenheit = undefined
