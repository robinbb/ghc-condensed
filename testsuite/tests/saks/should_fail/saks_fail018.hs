
module SAKS_Fail018 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

data P w

-- j = k, x = a
type T :: forall k. forall (a :: k) -> Type
data T (x :: j) = MkT (P k) (P j) (P x)    -- 'k' is not brought into scope by the standalone kind signature
