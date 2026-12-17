average :: [Int] -> Double 
average [] = error "average: empty list" 
average xs = fromIntegral (sum xs) / fromIntegral (length xs) 

