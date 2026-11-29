{-# LANGUAGE MagicHash #-}

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- !!! unboxed field in newtype declaration

import GHC.Exts ( Int# )

newtype Unboxed = Unboxed Int#

f = [ Unboxed 1#, Unboxed 2# ] -- shouldn't be allowed!
