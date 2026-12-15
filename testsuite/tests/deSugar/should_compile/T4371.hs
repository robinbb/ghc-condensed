{-# LANGUAGE ViewPatterns #-}
module T4371 where

import Data.Maybe (Maybe(Just))

import Data.Typeable
import Prelude (error)

data E1 = E1
data E2 = E2

f :: Typeable a => a-> ()
f x = case x of
  (cast -> Just E1) -> ()
  (cast -> Just E2) -> ()
  _ -> error "f: unexpected value"
