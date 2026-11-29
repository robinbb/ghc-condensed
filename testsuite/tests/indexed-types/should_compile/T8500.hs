{-# LANGUAGE Haskell2010 #-}
 {-# LANGUAGE TypeFamilies #-}

module T8500 where

import Data.Bool (Bool)
import Data.Int (Int)
import Prelude (Double)

import T8500a

instance C Int where
   type F Int = Double

instance C Bool
