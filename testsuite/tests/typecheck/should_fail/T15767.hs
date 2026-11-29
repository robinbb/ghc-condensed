{-# LANGUAGE FunctionalDependencies #-}

module T15767 where

import Data.Bool (Bool)

class C a b | b -> a where f :: a -> b

y = x where
  x :: (C () b, C Bool b) => b
  x  = f ()
