module T10194 where

import Data.Function ((.))

type X = forall a . a

comp :: (X -> c) -> (a -> X) -> (a -> c)
comp = (.)
