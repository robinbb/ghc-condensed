
module SAKS_Fail004 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

-- See also: T16263
type Q :: Eq a => Type
data Q
