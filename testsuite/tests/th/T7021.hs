{-# LANGUAGE TemplateHaskell #-}
module T7021 where

import Prelude

import T7021a

func :: a -> Int
func = $(test)
