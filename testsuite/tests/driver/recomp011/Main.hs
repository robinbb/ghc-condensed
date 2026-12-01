{-# LANGUAGE CPP #-}
module Main where

import Prelude (fromInteger)

import Text.Show (Show(show))
import System.IO (putStrLn)
import Data.List ((++))

-- the second A.hsinc uses (++); an unused import is an error
_u = (++)

#include "A.hsinc"
#include "B.hsinc"
