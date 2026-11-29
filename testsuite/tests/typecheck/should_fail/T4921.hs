module T4921 where

import Data.Tuple (fst)
import Data.Char (Char)
import Data.Int (Int)
import Prelude (undefined)

class C a b where
    f :: (a,b)

instance C Int Char where
    f = undefined

x = fst f

y = fst f :: Int
