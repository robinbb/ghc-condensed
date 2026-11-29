-- !!! ds021 -- hairier uses of guards

module ShouldCompile where

import Data.Bool (Bool(False, True))
import Data.Eq (Eq((/=), (==)))

f x y z | x == y     = []
        | x /= z     = []
        | True       = []
        | False      = []
