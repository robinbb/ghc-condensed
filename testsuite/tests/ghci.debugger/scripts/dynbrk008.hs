import Data.Int (Int)
f :: Int -> [Int]
f i = [ j | j <- [i], h <- [j], _ <- [h]]

g i = i