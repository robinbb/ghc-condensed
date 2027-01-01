{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Trustworthy #-}

-- | This module is marked trustworthy but is inferred safe, which is an
-- error that -w does not hide.
module TrustworthySafe02 where

import Prelude

g :: Int
g = 1
