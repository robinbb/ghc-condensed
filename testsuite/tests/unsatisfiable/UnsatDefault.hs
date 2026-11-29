{-# LANGUAGE DefaultSignatures #-}

module UnsatDefault where

import Data.Int (Int)

import GHC.TypeError

class C a where
  method :: a
  default method :: Unsatisfiable (Text "Please define the method manually. You can try...") => a
  method = unsatisfiable


instance C Int
