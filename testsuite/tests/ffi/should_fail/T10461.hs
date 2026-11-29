{-# LANGUAGE MagicHash, GHCForeignImportPrim #-}

module T10461 where
import Prelude  -- prelude-imports: no dump; list the names by hand
import GHC.Exts

foreign import prim cheneycopy :: Any -> Word#
