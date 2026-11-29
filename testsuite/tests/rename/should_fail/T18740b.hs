module T18740b where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Proxy

f (Proxy :: Proxy a) = a
