{-# OPTIONS_GHC -XTemplateHaskell #-}

-- #2017

module ShouldCompile where

 import Prelude

 $(do e <- [d| f a b
                 | a == b = a
                 | otherwise = b |]
      return e)

