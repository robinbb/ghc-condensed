{-# LANGUAGE EmptyDataDecls, StandaloneDeriving #-}
module Main where

import Prelude

data Z
deriving instance Eq Z

g :: Z
g = g

main :: IO ()
main = print (g == g)
