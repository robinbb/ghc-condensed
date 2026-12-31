module T13290 where

import Prelude

data Foo = Bar Int Char | Baz Char

{-# RULES
"BarBaz" Bar 0 'a' = Baz 'b'
 #-}
