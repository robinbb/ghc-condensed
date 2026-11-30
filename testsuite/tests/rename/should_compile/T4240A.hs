
module T4240A where

import Prelude (fromInteger)

import Data.Int (Int)

class C a where
    m :: a

instance C Int where
    m = 5

