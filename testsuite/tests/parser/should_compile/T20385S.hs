{-# LANGUAGE MultiWayIf #-}
module Main where

import Data.Bool (otherwise)
import Control.Applicative (Applicative(pure))

main = pure ()

foo :: forall a. a -> a
foo x = if | otherwise -> (x :: a)
