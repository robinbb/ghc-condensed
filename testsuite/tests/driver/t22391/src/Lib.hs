module Lib
    ( someFunc, blah
    ) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Lib.A ()
import Lib.B ()

blah = 3

someFunc :: IO ()
someFunc = putStrLn "someFunc"
