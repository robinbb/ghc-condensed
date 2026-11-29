{-# LANGUAGE TypeFamilies #-}

module DkNameRes where

import Data.Bool (Bool(True))

import Data.Proxy
import Data.Kind

type IfK :: Proxy (j :: Bool) -> Type
type family IfK e where
   IfK (_ :: Proxy True) = ()
