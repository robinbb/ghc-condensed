{-# LANGUAGE MagicHash #-}

module Main (main) where

import System.IO (print)

import GHC.Prim
import GHC.Types

main :: IO ()
main = print (I# (1# +# 2# *# 3# +# 4#))

