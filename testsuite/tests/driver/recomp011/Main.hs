{-# LANGUAGE CPP #-}
module Main where

import Prelude

-- the second A.hsinc uses (++); an unused import is an error
_u = (++)

#include "A.hsinc"
#include "B.hsinc"
