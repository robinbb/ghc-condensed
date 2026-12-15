{-# LANGUAGE Haskell2010 #-}
-- | Only uses deriving of Typeable so should be considered safe
module SafeInfered02_A where

import Prelude (fromInteger)

import Data.Int (Int)


data G = G Int

f :: Int
f = 1

