{- LANGUAGE TemplateHaskell #-}

-- Template Haskell type splices
module T3177 where

import Prelude (fromInteger)

import Data.Maybe (Maybe)
import Data.Function (id)
import Data.Functor (Functor(fmap))
import Data.Int (Int)

f :: $(id [t| Int |])
f = 3

class C a where
  op :: a -> a

instance C a => C ($([t| Maybe |]) a) where
  op x = fmap op x

