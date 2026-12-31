
module T9017 where

import Prelude

import Control.Arrow

foo :: a b (m b)
foo = arr return
