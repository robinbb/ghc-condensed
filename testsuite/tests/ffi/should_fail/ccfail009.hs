{-# LANGUAGE GHCForeignImportPrim, MagicHash #-}

module Ccfail009 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

foreign import prim unsafe "my_primop" myPrimop :: Int# -> Int#