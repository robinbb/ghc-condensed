{-# LANGUAGE CPP #-}

-- | CPP should still be allowed
module Main where

import Prelude

#include "Flags01_A.cpp"

#define mainn main=putStrLn str

mainn

