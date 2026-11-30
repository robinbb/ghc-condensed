{-# LANGUAGE Haskell2010 #-}
module DeprecatedModule2 {-# DEPRECATED "Use Foo instead" #-} where

import GHC.Records (getField)

import Prelude

foo :: Int
foo = 23
