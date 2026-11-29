{-# LANGUAGE TemplateHaskell, TypeFamilies #-}

module T9081 where

import Data.Bool (Bool)
import Prelude (type (~))

import Data.Proxy

$( [d|
  class kproxy ~ 'KProxy => C (kproxy :: KProxy a) where
    type TF (x :: a) :: Bool
  |])
