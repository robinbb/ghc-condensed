{-# LANGUAGE BangPatterns #-}
-- Main.hs
module Main (main) where

import Data.Function (($))
import System.IO (IO)

import NetworkRequestHeader

import Control.Monad

main :: IO ()
main = void $ parseHeaderLines []

