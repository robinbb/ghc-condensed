
module T18863c where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

type D :: forall j -> forall i -> (i -> j) -> Type
data D :: forall j -> forall i.   (i -> j) -> Type
