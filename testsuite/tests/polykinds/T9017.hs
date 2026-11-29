
module T9017 where

import Control.Monad (Monad(return))

import Control.Arrow

foo :: a b (m b)
foo = arr return
