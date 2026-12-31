{-# LANGUAGE TypeApplications #-}

module Main (main) where

import Prelude

import qualified EncodingSpec as Spec
import TestUtil

main :: IO ()
main = runTests (Spec.tests)

