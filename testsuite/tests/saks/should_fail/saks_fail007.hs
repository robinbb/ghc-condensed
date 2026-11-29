
module SAKS_Fail007 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

type May a :: Type
data May a = Nay | Yay a
