
module T15881 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

data A n (a :: n n) :: Type
