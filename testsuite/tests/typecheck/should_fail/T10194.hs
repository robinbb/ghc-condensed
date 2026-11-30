module T10194 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Function ((.))

type X = forall a . a

comp :: (X -> c) -> (a -> X) -> (a -> c)
comp = (.)
