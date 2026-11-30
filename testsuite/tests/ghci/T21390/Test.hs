module Test (mkTy) where

import Prelude (fromInteger)

import Data.Maybe (Maybe(Just))
import Data.Int (Int)
import Prelude (Num((+)))

import Lib

-- The bytecode interpreter will fail to tag the Just correctly here.
mkTy :: Int -> Ty
mkTy n = Ty (Just (n+1))

