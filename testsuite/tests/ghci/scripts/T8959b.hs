{-# LANGUAGE UnicodeSyntax #-}
module T8959b where

import Data.Int (Int)

foo :: Int -> Int
foo = ()

baz = () :: (forall a. a -> a) -> a

