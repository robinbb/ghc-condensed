{-# LANGUAGE TypeFamilies #-}
module T16391b where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

type family T (r :: RuntimeRep) :: TYPE r

foo :: T r
foo = foo
