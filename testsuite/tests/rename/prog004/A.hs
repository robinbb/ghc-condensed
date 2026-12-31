module A(foo, Bar(..)) where

import Prelude

foo :: Bar
foo = MkBar 42

data Bar = MkBar Int
