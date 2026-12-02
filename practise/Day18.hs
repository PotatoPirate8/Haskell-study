module Day18 where

type Name = String

data Term
  = Var Name
  | Lam Name Term
  | App Term Term
  | Lit Int
  | Succ
  deriving (Show, Eq)

freeVars :: Term -> [Name]
freeVars = undefined

freshName :: [Name] -> Name -> Name
freshName = undefined

subst :: Name -> Term -> Term -> Term
subst = undefined

stepCBN :: Term -> Maybe Term
stepCBN = undefined

stepNormal :: Term -> Maybe Term
stepNormal = undefined

evalSteps :: (Term -> Maybe Term) -> Term -> Term
evalSteps step t = maybe t (evalSteps step) (step t)

prettyTerm :: Term -> String
prettyTerm = undefined

traceEval :: Int -> (Term -> Maybe Term) -> Term -> [String]
traceEval = undefined

cZero, cSucc, cAdd, cTwo, cThree :: Term
cZero  = undefined
cSucc  = undefined
cAdd   = undefined
cTwo   = undefined
cThree = undefined

toInt :: Term -> Term
toInt = undefined
