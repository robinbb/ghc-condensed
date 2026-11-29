{-# LANGUAGE MagicHash #-}
module T5478 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

data Foo = Foo0 ByteArray#  deriving Show
