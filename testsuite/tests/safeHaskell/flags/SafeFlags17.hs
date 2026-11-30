{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Safe #-}
{-# OPTIONS_GHC -fpackage-trust #-}
-- | Basic test to see if Safe flags compiles
module SafeFlags17 where

-- Prelude is Trustworthy; the Safe modules that also export these names
-- would add ghc-internal to the packages this module requires trusted.
import Prelude (fromInteger)

import Prelude (Int)

f :: Int
f = 1

