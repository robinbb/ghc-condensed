module T10194 where

import Prelude

type X = forall a . a

comp :: (X -> c) -> (a -> X) -> (a -> c)
comp = (.)
