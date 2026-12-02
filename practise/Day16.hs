module Day16 where

-- Optional helper AST to verify your manual free-variable calculations in GHCi.
data LTerm = LVar String | LLam String LTerm | LApp LTerm LTerm deriving (Show, Eq)

freeVarsL :: LTerm -> [String]
freeVarsL = undefined
