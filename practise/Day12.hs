module Day12 where

type Graph a = [(a, [a])]

neighbors :: Eq a => a -> Graph a -> [a]
neighbors v g = maybe [] id (lookup v g)

bfs :: Eq a => Graph a -> a -> [a]
bfs = undefined

hasPath :: Eq a => Graph a -> a -> a -> Bool
hasPath = undefined

allPaths :: Eq a => Graph a -> a -> a -> [[a]]
allPaths = undefined

hasCycle :: Eq a => Graph a -> Bool
hasCycle = undefined

data CNode a = CNode Int a [CNode a]

cycle4 :: CNode String
cycle4 = undefined

collectIDs :: CNode a -> [(Int, a)]
collectIDs = undefined

type WGraph a = [(a, [(a, Int)])]

shortestPath :: Eq a => WGraph a -> a -> a -> Maybe (Int, [a])
shortestPath = undefined
