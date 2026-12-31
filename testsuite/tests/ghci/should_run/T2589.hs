{-# LANGUAGE MagicHash #-}
module Main where

import Prelude

import GHC.Ptr
import GHC.Exts

main = print (Ptr nullAddr# == nullPtr)
