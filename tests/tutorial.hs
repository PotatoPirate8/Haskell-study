import Data.List 
import System.IO 

-- concat to list
list = 2 : 5 : 1 : 56 : 12 : []

-- length of list
lengthList = length list

-- add to list
list1 = 4 : list

-- list is empty 
isEmpty = null list1

-- list indexing
list1First = list1 !! 0
list1Second = list1 !! 1
list1Third = list1 !! 2

-- heads and tails
list1Head = head list1
list1Last = last list1

-- evertying except last and first
list1Init = init list1
list1Tail = tail list1

-- taking first n elements
list1Take2 = take 2 list1 -- [4, 2]
list1Take3 = take 3 list1 -- [4, 2, 3]

-- everything except the first n numbers
list1Drop2 = drop 2 list1
list1Drop3 = drop 3 list1

-- is n in list
is3InList1 = 3 `elem` list1
is12InList1 = 12 `elem` list1

-- max and min
maxList1 = maximum list1
minList1 = minimum list1

-- special list creation
infiniteEvenNumbers = [2,4..]
tenTwos = take 10 (repeat 2)
cyclingList = take 20 (cycle[1,2,3,4,5])
