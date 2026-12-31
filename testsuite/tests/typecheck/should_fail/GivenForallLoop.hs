
module GivenForallLoop where

import Prelude

type family F a b

loopy :: (a ~ (forall c. F a c)) => a -> b
loopy x = x
