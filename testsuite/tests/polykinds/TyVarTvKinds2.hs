
module TyVarTvKinds2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

data SameKind :: k -> k -> Type

data Q (a :: k1) (b :: k2) c = MkQ (SameKind a b)
