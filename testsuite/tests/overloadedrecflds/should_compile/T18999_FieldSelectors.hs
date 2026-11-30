module T18999_FieldSelectors where

import Prelude (fromInteger)

import Data.Int (Int)

data Foo = Foo { not :: Int }

foo = Foo { not = 1 }
y = foo { not = 2 }
