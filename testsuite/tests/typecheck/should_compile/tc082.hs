-- !!! tc082: an instance for functions
--
module ShouldSucceed where

import Data.Bool (Bool(True))
import Data.Function (id)

class Normal a
        where
        normal :: a -> Bool

instance Normal ( a -> b ) where
        normal _ = True

f x = normal id
