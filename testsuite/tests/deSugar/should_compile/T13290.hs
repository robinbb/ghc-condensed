module T13290 where

import Prelude (fromInteger)

import Data.Char (Char)
import Data.Int (Int)

data Foo = Bar Int Char | Baz Char

{-# RULES
"BarBaz" Bar 0 'a' = Baz 'b'
 #-}
