
module T14066f where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Proxy

-- a can't come before k.
type P a k = Proxy (a :: k)
