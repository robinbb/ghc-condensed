module T15116a where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Proxy

data B = MkB (Proxy 'MkB)
