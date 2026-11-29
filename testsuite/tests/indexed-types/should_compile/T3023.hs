{-# OPTIONS_GHC -fno-warn-redundant-constraints #-}
{-# OPTIONS_GHC -fwarn-missing-signatures #-}
{-# LANGUAGE FunctionalDependencies, UndecidableInstances #-}

module Bug where

import Data.Bool (Bool)
import Data.Int (Int)
import Prelude (undefined)

class C a b | a -> b, b -> a where
    f :: a -> b

instance C Int Bool where
    f = undefined
instance (C a c, C b d) => C (a -> b) (c -> d) where
    f = undefined

foo :: Int -> Int
foo = undefined

bar = f foo
