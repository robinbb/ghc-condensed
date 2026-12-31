
module T8020 where

import Prelude

type family F a b where
  F (Maybe a) [a] = Int
  F _ _           = Bool

data Proxy a = P

type family G

foo :: Proxy d -> F d d -> Bool
foo _ = not

bar :: Bool -> Bool
bar = foo (P :: Proxy G)
