{-# LANGUAGE Haskell2010 #-}
module Bug1035 where

import GHC.Records (getField)

import Prelude

data Foo = Bar

data Bar = Foo

-- | A link to 'Bar'
foo :: ()
foo = ()
