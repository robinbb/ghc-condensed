{-# OPTIONS_GHC -XMonadComprehensions -XTransformListComp #-}

module Foo where

import Control.Monad (fmap, return, (>>=))
import Prelude (fromInteger)

import Data.List (take)

import Data.List (inits)
import GHC.Exts

foo = [ ()
      | x <- [1..10]
      , then take 5
      , then sortWith by x
      , then group by x using groupWith
      , then group using inits
      , then group by x using groupWith
      ]

