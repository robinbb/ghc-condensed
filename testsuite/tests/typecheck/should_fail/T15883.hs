
module T15883 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

newtype Foo rep = MkFoo (forall (a :: TYPE rep). a)
