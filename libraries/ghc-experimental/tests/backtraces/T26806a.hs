module Main where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.Bool (Bool(True))
import Data.Function (($))
import Data.Int (Int)
import System.IO (IO)

import GHC.Stack.Annotation.Experimental
import Control.Exception
import Control.Exception.Backtrace

main :: IO ()
main = do
  setBacktraceMechanismState IPEBacktrace True
  annotateCallStackIO $ do
    annotateStackShowIO ([1..4] :: [Int]) $ do
      annotateStackStringIO "Lovely annotation" $ do
        throwIO $ ErrorCall "Backtrace Test"

