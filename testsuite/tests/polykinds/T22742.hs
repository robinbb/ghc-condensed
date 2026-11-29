module T22742 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts (TYPE)

data T (a :: TYPE r) = MkT

f :: T @(f a b) () -> ()
f MkT = ()
