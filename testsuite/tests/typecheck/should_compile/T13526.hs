{-# LANGUAGE GHC2021 #-}

module T13526 where

import Data.Maybe (Maybe(Just))
import Data.Char (Char)
import Prelude (error)

class C a where
  op :: a -> a

instance {-# OVERLAPPING #-} C [Char] where
  op x = x

instance C a => C [a] where
  op (x:_) = [op x]
  op _ = error "op: unexpected argument"

instance C a => C (Maybe a) where
  op _ = error "urk"

-- We should get no complaint
foo :: C [a] => a -> [a]
foo x = op [x]

bar :: C (Maybe a) => a -> Maybe a
bar x = op (Just x)
