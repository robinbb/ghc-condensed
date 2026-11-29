module T16517 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Proxy
class C a where m :: Proxy (a :: k)
