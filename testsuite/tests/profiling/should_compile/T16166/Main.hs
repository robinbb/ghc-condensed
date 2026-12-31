{-# LANGUAGE BangPatterns #-}
-- Main.hs
module Main (main) where

import Prelude

import NetworkRequestHeader

import Control.Monad

main :: IO ()
main = void $ parseHeaderLines []

