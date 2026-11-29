{-# LANGUAGE MagicHash #-}
module T2700 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

import Data.Data
import Data.Typeable

data Foo = MkFoo Int#
           deriving (Typeable, Data)
