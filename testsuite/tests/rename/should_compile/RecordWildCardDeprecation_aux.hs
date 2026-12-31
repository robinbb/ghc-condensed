-- y is exported on its own with a deprecation; a second Foo(y) item
-- beside Foo(Foo, x, z) would be a duplicate export, an error
module RecordWildCardDeprecation_aux(Foo(Foo, x, z), {-# DEPRECATED "export depr" #-} y) where

import Prelude

data Foo = Foo { x :: Int, y :: Bool, z :: Char }

{-# DEPRECATED x "name depr" #-}
