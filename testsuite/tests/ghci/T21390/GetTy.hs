{-# OPTIONS_GHC -fobject-code #-}

module GetTy (getTy) where

import Data.Maybe (Maybe(Just, Nothing))
import Data.Int (Int)
import Prelude (error)

import Lib

getTy :: Ty -> Int
getTy (Ty (Just n)) = n
getTy (Ty Nothing) = error "uh oh"
