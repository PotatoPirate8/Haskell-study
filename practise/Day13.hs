module Day13 where

type Node = Int
type Adj b = [(b, Node)]
type Context a b = (Adj b, Node, a, Adj b)

data Gr a b
  = Empty
  | Context a b :& Gr a b
  deriving (Show, Eq)
infixr 5 :&

isEmpty :: Gr a b -> Bool
isEmpty = undefined

ufold :: (Context a b -> c -> c) -> c -> Gr a b -> c
ufold = undefined

nodes :: Gr a b -> [Node]
nodes = undefined

match :: Node -> Gr a b -> (Maybe (Context a b), Gr a b)
match = undefined

dfsInd :: [Node] -> Gr a b -> [Node]
dfsInd []     _     = []
dfsInd _      Empty = []
dfsInd (v:vs) g =
  case match v g of
    (Nothing, g')             -> dfsInd vs g'
    (Just (_, _, _, out), g') -> v : dfsInd (map snd out ++ vs) g'

bfsInd :: [Node] -> Gr a b -> [Node]
bfsInd = undefined

indeg :: Node -> Gr a b -> Int
indeg = undefined

outdeg :: Node -> Gr a b -> Int
outdeg = undefined

gmap :: (Context a b -> Context c d) -> Gr a b -> Gr c d
gmap = undefined

grev :: Gr a b -> Gr a b
grev = undefined
