{-# LANGUAGE PatternSynonyms #-}
module Main where

import Prelude

pattern First x <- x:_ where
  First x = foo [x, x, x]

foo :: [a] -> [a]
foo xs@(First x) = replicate (length xs + 1) x
foo _ = error "foo: unexpected argument"

main = mapM_ print $ First ()
