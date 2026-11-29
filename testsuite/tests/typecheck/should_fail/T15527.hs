{-# LANGUAGE Haskell2010 #-}
module T15527 where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: (Int -> Int) -> (Int -> Int) -> (Int -> Int)
f =  (.) @Int
