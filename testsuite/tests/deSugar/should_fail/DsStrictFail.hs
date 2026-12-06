{-# LANGUAGE Strict, GHC2021 #-}
module Main where

import Data.Bool (Bool(False), not)
import Control.Monad (Monad(return))

main = let False = not False
       in return ()
