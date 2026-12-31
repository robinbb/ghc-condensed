{-# LANGUAGE PatternSynonyms #-}
module Main where

import Prelude

pattern First x <- x:_ where
  First x = [x]

main = mapM_ print $ First ()
