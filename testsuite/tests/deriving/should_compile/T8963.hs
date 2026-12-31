{-# LANGUAGE GeneralizedNewtypeDeriving #-}

module T8963 where

import Prelude

class C c where
   data F c r

instance C Int where
   newtype F Int r = F (IO r) deriving (Functor)
