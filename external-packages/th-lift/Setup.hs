
module Main (main) where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Maybe (Maybe(Nothing))
import System.IO (IO, print)

import Distribution.Simple

main :: IO ()
main = defaultMain

