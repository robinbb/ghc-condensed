{-# LANGUAGE UnicodeSyntax #-}
module T8959b where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Int (Int)

foo :: Int -> Int
foo = ()

baz = () :: (forall a. a -> a) -> a

