{-# OPTIONS_GHC -fobject-code #-}

module GetTy (getTy) where

import Prelude

import Lib

getTy :: Ty -> Int
getTy (Ty (Just n)) = n
getTy (Ty Nothing) = error "uh oh"
