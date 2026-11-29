
module T16344 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

data T ka (a::ka) b  = MkT (T Type           Int   Bool)
                           (T (Type -> Type) Maybe Bool)
