{-# LANGUAGE GHCForeignImportPrim #-}

module T21305_fail where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

foreign import prim "g" g :: forall (l :: Levity). Any @(TYPE (BoxedRep l)) -> Any

foreign import prim "f" f :: Any @(TYPE IntRep) -> Any
