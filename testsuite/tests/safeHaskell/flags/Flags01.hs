{-# LANGUAGE CPP #-}

-- | CPP should still be allowed
module Main where

import Data.String (String)
import System.IO (putStrLn)

#include "Flags01_A.cpp"

#define mainn main=putStrLn str

mainn

