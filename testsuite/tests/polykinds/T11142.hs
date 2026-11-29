
module T11142 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

data SameKind :: k -> k -> Type

foo :: forall b. (forall k (a :: k). SameKind a b) -> ()
foo = undefined
