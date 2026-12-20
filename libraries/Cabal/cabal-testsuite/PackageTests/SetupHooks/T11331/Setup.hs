

module Main where

-- Cabal
import Prelude  -- prelude-imports: no dump; list the names by hand
import Distribution.Simple ( defaultMainWithSetupHooks )

-- T11331
import SetupHooks ( setupHooks )

--------------------------------------------------------------------------------

main :: IO ()
main = defaultMainWithSetupHooks setupHooks
