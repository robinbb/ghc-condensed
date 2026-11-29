module Bug where

import Data.List (foldr)
import Data.Function (id, (.))

compose :: [a -> a] -> a -> a
compose =  foldr (.) id

class Compose a where
    compose1 :: a -> a -> a
