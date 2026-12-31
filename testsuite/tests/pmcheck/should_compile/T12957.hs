module T12957 where

import Prelude

data A = N | A { b :: Bool }
f = case [] of (_:_) -> case () of
                          _a -> undefined
