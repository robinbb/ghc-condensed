{-# LANGUAGE TypeFamilies, GeneralizedNewtypeDeriving #-}

module T8963 where

import Data.Functor (Functor)
import Data.Int (Int)
import System.IO (IO)

class C c where
   data F c r

instance C Int where
   newtype F Int r = F (IO r) deriving (Functor)
