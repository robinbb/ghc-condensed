
module Main where

import Control.Monad (Monad(return))

import B ()
-- REMOVING THIS OR MOVING THIS OVER "import B" FIXES IT:
import C ()

main = return ()