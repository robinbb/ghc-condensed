{-# LANGUAGE MagicHash #-}
module T23212 where

import GHC.Prim

-- the import is the test: it keeps ghc-prim a used package; an unused import
-- is an error
_u = (+#)
