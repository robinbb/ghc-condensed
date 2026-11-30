module Main where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.Function (id)
import Control.Monad ((=<<))
import Data.Int (Int)
import Text.Show (Show)
import System.IO (print)

import GHC.InfoProv

data D = D Int deriving Show

ff = id (D 5)
{-# NOINLINE ff #-}
{-# NOINLINE qq #-}

qq x = D x

caf = D 5

main = do
  print =<< whereFrom (D 5)
  print =<< whereFrom caf
  print =<< whereFrom (id (D 5))
