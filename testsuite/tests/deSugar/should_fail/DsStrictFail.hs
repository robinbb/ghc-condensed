{-# LANGUAGE Strict, GHC2021 #-}
module Main where

import Data.Bool (Bool(False, True))
import Control.Monad (Monad(return))

main = let False = True
       in return ()
