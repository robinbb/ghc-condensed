module T15474 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

data Proxy a

type Forall = forall t. Proxy t

f1 :: forall (t :: Type). Proxy t
f1 = f1

f2 :: Forall
f2 = f1
