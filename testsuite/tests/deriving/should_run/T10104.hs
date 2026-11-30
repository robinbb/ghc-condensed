{-# LANGUAGE MagicHash #-}
module Main where

import Control.Monad ((>>))

import Data.Function (($))
import Text.Show (Show)
import System.IO (print)

import GHC.Exts

data P = Positives Int# Float# Double# Char# Word# deriving Show
data N = Negatives Int# Float# Double# deriving Show

main = do
  print $ Positives 42# 4.23# 4.23## '4'# 4##
  print $ Negatives -4# -4.0# -4.0##
