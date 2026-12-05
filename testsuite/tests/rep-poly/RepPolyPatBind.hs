{-# LANGUAGE Haskell2010 #-}

{-# LANGUAGE MagicHash #-}
{-# LANGUAGE UnboxedTuples #-}

module RepPolyPatBind where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind
import GHC.Exts

foo :: forall rep (a :: TYPE rep). () -> a
foo _ =
  let
    x, _y :: a
    (# x, _y #) = undefined
  in x
