{-# LANGUAGE LinearTypes #-}
module LinearRecFieldMany where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts (Multiplicity(..))

data C = C { urC %'Many :: Int }

test :: Int %1 -> C
test x = C x

test2 :: Int %1 -> C
test2 x = C { urC = x }
