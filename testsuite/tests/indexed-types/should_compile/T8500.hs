{-# LANGUAGE Haskell2010 #-}

module T8500 where

import Prelude

import T8500a

instance C Int where
   type F Int = Double

instance C Bool
