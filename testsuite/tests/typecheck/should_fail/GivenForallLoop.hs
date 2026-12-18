
module GivenForallLoop where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Prelude (type (~))

type family F a b

loopy :: (a ~ (forall c. F a c)) => a -> b
loopy x = x
