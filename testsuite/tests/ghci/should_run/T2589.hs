{-# LANGUAGE MagicHash #-}
module Main where

import Data.Eq (Eq((==)))
import System.IO (print)

import GHC.Ptr
import GHC.Exts

main = print (Ptr nullAddr# == nullPtr)
