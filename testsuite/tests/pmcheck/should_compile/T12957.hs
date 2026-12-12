module T12957 where

import Data.Bool (Bool)
import Prelude (undefined)

data A = N | A { b :: Bool }
f = case [] of (_:_) -> case () of
                          _a -> undefined
