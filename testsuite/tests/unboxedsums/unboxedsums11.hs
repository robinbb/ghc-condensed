{-# LANGUAGE UnboxedSums, MagicHash #-}

module Main where

import Control.Monad ((>>))

import Data.String (String)
import System.IO (IO, print)
import Prelude (undefined)

type Ty = (# () | () #)

{-# NOINLINE showTy #-}
showTy :: Ty -> String
showTy (# _ | #)  = "(# _ | #)"
showTy (# | () #) = "(# | () #)"

main :: IO ()
main = do
  print (showTy (# undefined | #))
  print (showTy (# | () #))
