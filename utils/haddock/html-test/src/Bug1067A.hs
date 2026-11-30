{-# LANGUAGE Haskell2010 #-}
{-# language PatternSynonyms #-}
module Bug1067A ( Foo(P) ) where

import GHC.Records (getField)

import Prelude

-- | A foo
data Foo = Foo

-- | A pattern
pattern P :: Foo
pattern P = Foo
