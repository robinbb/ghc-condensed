
module Main where

import Control.Monad (fail, (>>))

import Data.Maybe (Maybe(Just))
import Data.Function (($))
import Control.Monad (Monad((>>=)))
import System.IO (IO, print)

import GHC
import GHC.Utils.Monad

import System.Environment

main :: IO ()
main = do [libdir] <- getArgs
          runGhc (Just libdir) doit

doit :: Ghc ()
doit = do
  getSessionDynFlags >>= setSessionDynFlags
  dyn <- dynCompileExpr "()"
  liftIO $ print dyn

