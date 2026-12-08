{-# LANGUAGE BangPatterns #-}

module Main where

import Data.Maybe (Maybe(Just))
import Data.Bool (Bool(False, True))
import System.IO (print)
import Prelude (undefined)
import Prelude (error)

-- This should fail even though _y is unused
f x = let !(_y, ()) = case Just undefined of { Just (Just _y) -> (_y, ()); _ -> error "f: unexpected value" } in True

main = print (f False)
