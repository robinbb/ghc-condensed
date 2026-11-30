module Prelude (
    module Prelude.Compat
  , Semigroup (..)
)
where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Prelude.Compat
import Data.Semigroup (Semigroup ((<>)))
