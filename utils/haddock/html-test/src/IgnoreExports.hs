{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_HADDOCK ignore-exports #-}
module IgnoreExports (Foo, foo) where

import Prelude

-- | documentation for Foo
data Foo = Bar -- ^ Documentation for Bar

-- | documentation for foo
foo :: Int
foo = 23

-- | documentation for bar
bar :: Int
bar = 23

-- Kept alive while unexported: documenting them hidden is the point.
{-# ANN Bar () #-}
{-# ANN bar () #-}
