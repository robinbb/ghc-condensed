
module Main where

import Prelude

import B ()
-- REMOVING THIS OR MOVING THIS OVER "import B" FIXES IT:
import C ()

main = return ()