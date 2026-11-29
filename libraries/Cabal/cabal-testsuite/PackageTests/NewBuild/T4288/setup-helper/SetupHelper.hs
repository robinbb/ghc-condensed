module SetupHelper (setupHelperDefaultMain) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Distribution.Simple

setupHelperDefaultMain = putStrLn "This is setup-helper-1.0." >> defaultMain
