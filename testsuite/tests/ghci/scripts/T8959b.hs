{-# LANGUAGE UnicodeSyntax #-}
module T8959b where

import Prelude

foo :: Int -> Int
foo = ()

baz = () :: (forall b. b -> b) -> a

