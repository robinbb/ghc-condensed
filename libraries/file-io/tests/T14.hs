{-# LANGUAGE QuasiQuotes #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TypeApplications #-}

module Main where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Data.String (fromString)
import Prelude (fromInteger, fromRational, negate)

import Data.Either (Either(Left, Right))
import Data.Function (($))
import Control.Monad (Monad(return, (>>)), MonadFail(fail))
import System.IO (IO, print)

import Control.Exception
import System.OsPath ((</>), osp)
import qualified System.OsPath as OSP
import qualified System.File.OsPath as OSP
import System.IO.Temp

-- Test that 'readFile' does not create a file
-- https://github.com/hasufell/file-io/issues/14
main :: IO ()
main = withSystemTempDirectory "tar-test" $ \baseDir' -> do
  baseDir <- OSP.encodeFS baseDir'
  res <- try @SomeException $ OSP.readFile (baseDir </> [osp|foo|])
  case res of
    Left e -> print e >> return ()
    Right _ -> fail "Unexpectedly found file 'foo'"

