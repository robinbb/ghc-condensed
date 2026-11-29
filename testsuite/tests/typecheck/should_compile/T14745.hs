{-# LANGUAGE FunctionalDependencies #-}
module T14745 where

import Data.Bool (Bool)
import Data.Char (Char)
import Data.Int (Int)
import Prelude (undefined)

class C a b c | a -> b c

instance C Int Bool Char

f :: (C Int b c) => a -> c
f = undefined
