
module T23739b where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Tuple.Experimental
import GHC.TypeLits

g1 :: Int -> Unit
g1 Int = ()

g2 :: Int
g2 = Int
