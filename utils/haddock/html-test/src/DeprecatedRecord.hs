{-# LANGUAGE Haskell2010 #-}
module DeprecatedRecord where

import Prelude

-- | type Foo
data Foo = Foo {
  fooName  :: String -- ^ some name
, fooValue :: Int    -- ^ some value
}

{-# DEPRECATED fooValue "do not use this" #-}
