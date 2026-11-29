{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE StandaloneDeriving #-}

module ShouldFail0 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Generics (Generic)

data X = X

deriving instance Generic X

-- Should fail (no XDeriveGeneric)
