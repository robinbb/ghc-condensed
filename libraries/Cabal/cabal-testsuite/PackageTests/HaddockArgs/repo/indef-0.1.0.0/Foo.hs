module Foo where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Map

-- | A dummy function using 'Map'
f :: (a -> b) -> Map k a -> Map k b
f = fmap
