module Map
where

import Prelude  -- prelude-imports: no dump; list the names by hand

myMap :: (a -> b) -> [a] -> [b]
myMap f [] = []
myMap f (x:xs) = f x : myMap f xs
