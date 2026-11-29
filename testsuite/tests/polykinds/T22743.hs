module M where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts
import Data.Kind

f :: forall f (g :: Type) (a :: TYPE (f g)). Int -> a
f = f

x = f 0
