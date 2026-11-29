{-# LANGUAGE MagicHash #-}
module Main where

import Data.Function (($))
import System.IO (IO, print)

import GHC.Exts

main :: IO ()
main = print $ D# $ 3.0##
