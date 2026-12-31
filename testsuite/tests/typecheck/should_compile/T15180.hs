{-# LANGUAGE MagicHash #-}
module Main where

import Prelude

import Control.Exception
import System.Exit
import GHC.Exts

main :: IO ()
main = do
  let _a = throw $ toException ExitSuccess :: Int#
  return ()
