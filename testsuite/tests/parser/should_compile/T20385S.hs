{-# LANGUAGE MultiWayIf #-}
module Main where

import Prelude

main = pure ()

foo :: forall a. a -> a
foo x = if | otherwise -> (x :: a)
