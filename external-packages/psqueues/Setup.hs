module Main (main) where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Function (($))
import Data.Int (Int)
import System.IO (IO)

import Distribution.Simple

main :: IO ()
main = defaultMain
