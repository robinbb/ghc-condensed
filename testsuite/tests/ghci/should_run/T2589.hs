{-# LANGUAGE MagicHash #-}
module Main where

import Data.Eq (Eq((==)))
import System.IO (print)

import GHC.Ptr
import GHC.Exts
import Foreign.Ptr

main = print (Ptr nullAddr# == nullPtr)
