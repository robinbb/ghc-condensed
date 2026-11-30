{-# LANGUAGE GADTs #-}

module Main where

import Prelude (fromInteger)

import Data.Bool (Bool(True))
import Data.Char (Char)
import Data.Int (Int)
import Text.Show (Show)
import System.IO (print)

infix 5 :*: 
data T a where
  (:*:) :: Int -> a -> T a
  (:+:) :: Char -> T a -> T a
  deriving( Show )

 -- The Show should print (:*:) infix, but (:+:) prefix, 
 -- since it lacks a fixity declaration

main = print ('x' :+: (3 :*: True))
