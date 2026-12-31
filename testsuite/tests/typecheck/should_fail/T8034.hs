{-# LANGUAGE Haskell2010 #-}
module T8034 where

import Prelude

class C a where
  type F a
  foo :: F a -> F a
