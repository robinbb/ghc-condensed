
module RepPolyLambda where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind
import GHC.Exts

f :: forall r (a :: TYPE r). a -> a
f = \ x -> x
