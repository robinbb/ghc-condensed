{-# LANGUAGE PatternSynonyms #-}
module Main where

import Data.Function (($))
import Control.Monad (mapM_)
import System.IO (print)

pattern First x <- x:_ where
  First x = [x]

main = mapM_ print $ First ()
