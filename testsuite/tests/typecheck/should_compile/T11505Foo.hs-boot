module T11505Foo where

import Prelude

data Foo = Foo { x :: {-# UNPACK #-} !Int }
