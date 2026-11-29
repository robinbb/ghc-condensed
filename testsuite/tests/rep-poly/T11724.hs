
module T11724 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

data Foo (r :: RuntimeRep) (a :: TYPE r) = Foo a
