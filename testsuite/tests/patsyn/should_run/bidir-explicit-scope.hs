{-# LANGUAGE PatternSynonyms #-}
module Main where

import Prelude (fromInteger)

import Data.List (length, replicate)
import Data.Function (($))
import Control.Monad (mapM_)
import System.IO (print)
import Prelude (Num((+)))

pattern First x <- x:_ where
  First x = foo [x, x, x]

foo :: [a] -> [a]
foo xs@(First x) = replicate (length xs + 1) x

main = mapM_ print $ First ()
