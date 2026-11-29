module A(foo, Bar(..)) where

import Data.Int (Int)

foo :: Bar
foo = MkBar 42

data Bar = MkBar Int
