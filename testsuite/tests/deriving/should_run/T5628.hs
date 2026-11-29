{-# LANGUAGE EmptyDataDecls, StandaloneDeriving #-}
module Main where

import Data.Eq (Eq((==)))
import System.IO (IO, print)

data Z
deriving instance Eq Z

g :: Z
g = g

main :: IO ()
main = print (g == g)
