-- hledger-web package test suite. Also runnable via hledger-web --test.

module Main where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import System.IO (IO)

import Hledger.Web.Test (hledgerWebTest)

main :: IO ()
main = hledgerWebTest
