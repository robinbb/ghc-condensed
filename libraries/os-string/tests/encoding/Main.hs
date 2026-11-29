{-# LANGUAGE TypeApplications #-}

module Main (main) where

import System.IO (IO)

import qualified EncodingSpec as Spec
import TestUtil

main :: IO ()
main = runTests (Spec.tests)

