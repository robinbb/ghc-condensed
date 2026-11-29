module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Distribution.Simple ( defaultMainWithSetupHooks )
import SetupHooks ( setupHooks )

main :: IO ()
main = defaultMainWithSetupHooks setupHooks
