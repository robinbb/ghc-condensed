-- Test that we can call exitFailure in a forked process, and have it
-- communicated properly to the parent.

module Main where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.List ((++))
import Data.Maybe (Maybe(Just))
import Data.Bool (Bool(False, True))
import Data.Function (($))
import Data.Eq (Eq((/=)))
import Text.Show (Show(show))
import System.IO (IO)
import Prelude (error)

import Control.Monad
import System.Exit
import System.Posix.Process

main :: IO ()
main = do
  let exitCode = ExitFailure 72
      expected = Just (Exited exitCode)
  p <- forkProcess $ exitWith exitCode
  actual <- getProcessStatus True False p
  when (actual /= expected) $
    error $ "mismatch: expected = " ++ show expected ++ ", actual = " ++ show actual
