{-# LANGUAGE Haskell2010 #-}
module Bug where

import Prelude

foo :: foral a. a -> a
foo x = x
