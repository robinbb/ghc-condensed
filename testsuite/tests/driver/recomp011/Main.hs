{-# LANGUAGE CPP #-}
module Main where

import Prelude (fromInteger)

import Data.List ((++))
import Text.Show (Show(show))
import System.IO (putStrLn)

#include "A.hsinc"
#include "B.hsinc"
