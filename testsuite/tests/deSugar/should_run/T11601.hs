{-# LANGUAGE BangPatterns #-}

module Main where

import Data.Maybe (Maybe(Just))
import Data.Bool (Bool(False, True))
import System.IO (print)
import Prelude (undefined)

-- This should fail even though _y is unused
f x = let !(Just (Just _y)) = Just undefined in True

main = print (f False)
