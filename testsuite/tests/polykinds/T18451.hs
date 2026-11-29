module Bug where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

type Const a b = a
data SameKind :: k -> k -> Type

type T (k :: Const Type a) = forall (b :: k). SameKind a b
