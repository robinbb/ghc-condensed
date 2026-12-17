{-# LANGUAGE Haskell2010 #-}
module T8034 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

class C a where
  type F a
  foo :: F a -> F a
