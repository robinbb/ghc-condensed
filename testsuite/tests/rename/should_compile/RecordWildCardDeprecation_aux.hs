module RecordWildCardDeprecation_aux(Foo(Foo, x, z), {-# DEPRECATED "export depr" #-} Foo(y)) where

import Data.Bool (Bool)
import Data.Char (Char)
import Data.Int (Int)

data Foo = Foo { x :: Int, y :: Bool, z :: Char }

{-# DEPRECATED x "name depr" #-}