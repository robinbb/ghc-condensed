{-# LANGUAGE OverloadedLists #-}

module Weird where

import Prelude
import GHC.IsList (fromList, fromListN, toList)

import Data.Sequence

f :: Seq Int -> ()
f [0] = ()

