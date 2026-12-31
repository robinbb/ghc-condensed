{-# LANGUAGE MagicHash #-}
module Main where

import Prelude

import GHC.Exts

main :: IO ()
main = print $ D# $ 3.0##
