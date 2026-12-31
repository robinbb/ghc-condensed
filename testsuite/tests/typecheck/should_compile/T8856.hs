module T8856 where

import Prelude

import Data.Proxy

foo = (undefined :: Proxy a) :: forall a. Proxy a
