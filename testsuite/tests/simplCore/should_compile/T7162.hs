import Data.Function (id, (.))
import System.IO (print)
import Data.Char
{-# RULES "map-loop" [~] forall f . map' f = map' (id . f) #-}

{-# NOINLINE map' #-}
map' _ [] = []
map' f (x:xs) = f x : map' f xs

main = print (map' toUpper "Hello, World")
