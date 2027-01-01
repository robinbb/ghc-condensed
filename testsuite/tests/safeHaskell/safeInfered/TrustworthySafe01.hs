{-# LANGUAGE Trustworthy #-}

-- | This module is marked trustworthy and holds only safe code, but under
-- the default language GeneralizedNewtypeDeriving and DerivingVia stop safe
-- inference, so it is accepted (TrustworthySafe02 is the Haskell2010 case).
module TrustworthySafe01 where

import Prelude

g :: Int
g = 1

