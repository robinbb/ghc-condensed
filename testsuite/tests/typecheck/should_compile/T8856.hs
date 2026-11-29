module T8856 where

import Prelude (undefined)

import Data.Proxy

foo = (undefined :: Proxy a) :: forall a. Proxy a
