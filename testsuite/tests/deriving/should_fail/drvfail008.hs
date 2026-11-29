{-# LANGUAGE Haskell2010 #-}
-- Should fail without GeneralizedNewtypeDeriving
-- Succeeds with GeneralizedNewtypeDeriving

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Control.Monad.State

data S = S Int

newtype M a = M (StateT S IO a) deriving( Monad )




