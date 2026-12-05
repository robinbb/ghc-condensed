{-# LANGUAGE MagicHash #-}
module Main where

import Data.Function (($))
import Control.Monad (Monad(return))
import System.IO (IO)

import Control.Exception
import System.Exit
import GHC.Exts

main :: IO ()
main = do
  let _a = throw $ toException ExitSuccess :: Int#
  return ()
