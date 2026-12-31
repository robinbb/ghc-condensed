module Main where

import Prelude

main = do { let a = \_ -> seq undefined (+1)
          ; print $ (a `seq` a [] `seq` id) [0] }
