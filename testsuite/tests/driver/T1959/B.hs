module Main where

import Prelude

import C (x)
import GHC.Exts (inline)

main = print (inline x)
