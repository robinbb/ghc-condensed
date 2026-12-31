{-# LANGUAGE Haskell2010 #-}
-- | Only uses deriving of Typeable so should be considered safe
module SafeInfered02_A where

import Prelude


data G = G Int

f :: Int
f = 1

