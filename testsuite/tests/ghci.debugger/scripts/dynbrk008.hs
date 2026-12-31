import Prelude
f :: Int -> [Int]
f i = [ j | j <- [i], h <- [j], _ <- [h]]

g i = i