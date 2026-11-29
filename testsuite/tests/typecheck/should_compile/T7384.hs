{-# LANGUAGE FunctionalDependencies #-}

module T7384 where

import Data.Bool (Bool(False))

class Baz a b | a -> b where
   bar :: a -> ()

instance Baz Bool Bool where
   bar _ = ()

foo = bar False
