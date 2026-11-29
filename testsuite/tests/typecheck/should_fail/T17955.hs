module T17955 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Coerce

newtype T = Coercible () T => T ()
