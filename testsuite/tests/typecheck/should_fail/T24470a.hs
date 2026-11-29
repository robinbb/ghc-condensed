module T24470a where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Data
import Data.Kind

type SynBad :: forall k. k -> Type
type SynBad = Proxy :: j -> Type
