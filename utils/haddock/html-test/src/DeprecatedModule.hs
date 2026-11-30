{-# LANGUAGE Haskell2010 #-}
-- | Documentation for "DeprecatedModule".
module DeprecatedModule {-# DEPRECATED "Use \"Foo\" instead" #-} where

import GHC.Records (getField)

import Prelude

foo :: Int
foo = 23
