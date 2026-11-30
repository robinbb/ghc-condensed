{-# LANGUAGE TypeApplications #-}

module Main (main) where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import System.IO (IO)

import qualified EncodingSpec as Spec
import TestUtil

main :: IO ()
main = runTests (Spec.tests)

