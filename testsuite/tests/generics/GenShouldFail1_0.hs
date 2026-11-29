{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE StandaloneDeriving #-}

module ShouldFail1_0 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Generics (Generic1)

data X a = X

deriving instance Generic1 X

-- Should fail (no XDeriveGeneric)
