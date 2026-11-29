
module SAKS_Fail015 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)
import Data.Proxy (Proxy)

type T :: forall k. k -> Type
data T a = MkT (Proxy (a :: k))   -- 'k' is not brought into scope by the standalone kind signature
