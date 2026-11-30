{-# LANGUAGE GeneralizedNewtypeDeriving #-}

-- A newtype-deriving test

module Main where

import Control.Monad ((>>))

import Data.Char (Char)
import Text.Show (Show)
import System.IO (print)

class C a b where
  op :: a -> b -> b
instance C [a] Char where
  op [] x = x
  op _  x = 'z'

newtype T = T Char deriving( Show, C [a] )

main = do { print (op [] 'x')
          ; print (op [] (T 'y')) }
