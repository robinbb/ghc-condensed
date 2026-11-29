module Main where

import System.IO (print)

import C (x)
import GHC.Exts (inline)

main = print (inline x)
