{-# LANGUAGE TemplateHaskell #-}
module T7021 where

import Prelude (fromInteger)

import Data.Int (Int)

import T7021a

func :: a -> Int
func = $(test)
