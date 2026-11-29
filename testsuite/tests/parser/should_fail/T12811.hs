{-# LANGUAGE Haskell2010 #-}
module Bug where

import Data.String (String)

foo :: foral a. a -> a
foo x = x
