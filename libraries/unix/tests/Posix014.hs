{-# OPTIONS_GHC -Wno-deprecations #-}
-- !! Basic pipe usage
module Main (main) where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.List (length)
import Data.Function (($))
import Data.Eq (Eq((==)))
import System.IO (IO)
import Prelude (error, fromIntegral)

import Control.Monad
import System.Posix

main :: IO ()
main = do
  let str = "Hi, there - forked child calling"
  (rd, wd) <- createPipe
  _ <- forkProcess $ void $ fdWrite wd str
  (str', _) <- fdRead rd (fromIntegral (length str))
  unless (str == str') $
    error "should have received an identical string"
