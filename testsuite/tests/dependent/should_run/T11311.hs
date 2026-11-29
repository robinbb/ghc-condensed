module T11311 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

foo :: ()
foo = (id :: Type -> Type) undefined `seq` ()

main = print foo
