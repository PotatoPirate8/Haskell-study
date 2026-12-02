module Day14 where

-- Property checks to sanity-test before writing formal induction proofs.
data Tree a = Empty | Node a (Tree a) (Tree a) deriving (Show, Eq)

mirror :: Tree a -> Tree a
mirror Empty        = Empty
mirror (Node x l r) = Node x (mirror r) (mirror l)

sizeTree :: Tree a -> Int
sizeTree Empty        = 0
sizeTree (Node _ l r) = 1 + sizeTree l + sizeTree r

inorder :: Tree a -> [a]
inorder Empty        = []
inorder (Node x l r) = inorder l ++ [x] ++ inorder r

revAcc :: [a] -> [a] -> [a]
revAcc []     acc = acc
revAcc (x:xs) acc = revAcc xs (x:acc)

prop_appAssoc :: Eq a => [a] -> [a] -> [a] -> Bool
prop_appAssoc = undefined

prop_mapFusion :: Eq c => (b -> c) -> (a -> b) -> [a] -> Bool
prop_mapFusion = undefined

prop_mirrorMirror :: Eq a => Tree a -> Bool
prop_mirrorMirror = undefined

prop_sizeMirror :: Tree a -> Bool
prop_sizeMirror = undefined

prop_inorderMirror :: Eq a => Tree a -> Bool
prop_inorderMirror = undefined

prop_revAcc :: Eq a => [a] -> Bool
prop_revAcc = undefined
