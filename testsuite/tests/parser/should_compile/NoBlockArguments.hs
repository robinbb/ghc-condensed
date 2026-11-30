module NoBlockArguments where

import Prelude (fromInteger)

import Data.Function (id)
import Data.Int (Int)

-- Make sure things parse normally
f  :: a -> a
f = id

foo :: [Int]
foo = f [x | x <- [1 .. 10]]
