{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_HADDOCK ignore-exports #-}
module IgnoreExports (Foo, foo) where

import GHC.Records (getField)

import Prelude

-- | documentation for Foo
data Foo = Bar -- ^ Documentation for Bar

-- | documentation for foo
foo :: Int
foo = 23

-- | documentation for bar
bar :: Int
bar = 23
