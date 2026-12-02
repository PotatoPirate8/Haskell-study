module Day19 where

type Name = String
type Env  = [(Name, Value)]

data Expr
  = Lit Int
  | Var Name
  | Add Expr Expr
  | Sub Expr Expr
  | Mul Expr Expr
  | IfZero Expr Expr Expr
  | Lam Name Expr
  | App Expr Expr
  | Let Name Expr Expr
  | LetRec Name Name Expr Expr
  deriving (Show, Eq)

data Value
  = VInt Int
  | VClos Name Expr Env
  deriving (Show, Eq)

eval :: Env -> Expr -> Either String Value
eval = undefined

mapCPS :: (a -> (b -> r) -> r) -> [a] -> ([b] -> r) -> r
mapCPS = undefined

evalCPS :: Env -> Expr -> (Value -> r) -> (String -> r) -> r
evalCPS = undefined

productUntilZeroCPS :: [Int] -> Int
productUntilZeroCPS = undefined
