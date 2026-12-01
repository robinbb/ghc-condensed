module Main (main) where

import Control.Monad ((>>=), (>>))
import Prelude (fromInteger)

import Data.Bool (Bool(False, True))
import System.IO (IO)

import System.Posix

main :: IO ()
main = do
  sem <- semOpen "/test-001" OpenSemFlags {semCreate = True, semExclusive = False} stdFileMode 1
  semThreadWait sem
  semPost sem
