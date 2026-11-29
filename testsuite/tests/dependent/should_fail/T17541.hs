{-# LANGUAGE
             MagicHash,
             TypeFamilies,
             FunctionalDependencies,
             TypeFamilyDependencies #-}
module T17541 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts


type family Rep rep where
  Rep Int = IntRep

type family Unboxed rep = (urep :: TYPE (Rep rep)) | urep -> rep where
  Unboxed Int = Int#
