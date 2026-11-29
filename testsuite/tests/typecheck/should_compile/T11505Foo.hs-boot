module T11505Foo where

import Data.Int (Int)

data Foo = Foo { x :: {-# UNPACK #-} !Int }
