{-# LANGUAGE GeneralizedNewtypeDeriving #-}

-- A newtype-deriving test

module Main where

import Prelude

class C a b where
  op :: a -> b -> b
instance C [a] Char where
  op [] x = x
  op _  _ = 'z'

newtype T = T Char deriving( Show, C [a] )

main = do { print (op [] 'x')
          ; print (op [] (T 'y')) }
