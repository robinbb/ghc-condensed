{-# LANGUAGE BangPatterns #-}

module Main where

import Data.Maybe (Maybe(Just, Nothing))
import System.IO (print)

main = print (case Nothing of
                  !(~(Just x)) -> "ok"
                  Nothing   -> "bad")

