{-# LANGUAGE Trustworthy #-}

-- | This module is marked trustworthy but should be inferable as -XSafe.
-- The warning is on by default in this compiler, but under the default
-- language GeneralizedNewtypeDeriving and DerivingVia stop safe inference,
-- so none is reported (TrustworthySafe02 is the Haskell2010 case).
module TrustworthySafe01 where

import Prelude (fromInteger)

import Data.Int (Int)

g :: Int
g = 1

