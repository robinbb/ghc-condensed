{-# OPTIONS_GHC -fno-warn-redundant-constraints #-}
{-# LANGUAGE FunctionalDependencies #-}
-- !!! Functional dependencies
-- This broke an early impl of functional dependencies
-- (complaining about ambiguity)

module ShouldCompile where

import Prelude (error)
import Control.Monad (Monad)

class Foo r a | r -> a where
    foo :: r -> a
    foo = error "foo: not implemented"

instance Foo [m a] (m a)

bad:: Monad m => m a
bad = foo bar

bar:: Monad m => [m a]
bar = []
