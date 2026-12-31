{-# LANGUAGE TemplateHaskell #-}

module T9081 where

import Prelude

import Data.Proxy

$( [d|
  class kproxy ~ 'KProxy => C (kproxy :: KProxy a) where
    type TF (x :: a) :: Bool
  |])
