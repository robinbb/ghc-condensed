-- Tests created by Jan Stolarek <jan.stolarek@p.lodz.pl>

{-# LANGUAGE MagicHash #-}
module Main where

import Control.Monad ((>>))
import Prelude (fromRational)

import Data.Bool ((||))
import Data.Eq (Eq((==)))
import Data.String (String)
import System.IO (IO, print)
import Prelude (Integer, Num(fromInteger))

import GHC.Exts

main :: IO ()
main = do
  print (h 3.0##)
  print g
  print 3.14159

h :: Double# -> String
h n = if tagToEnum# (n ==## 3.0##) || tagToEnum# (n ==## 4.0##)
      then "First branch"
      else "Second branch"

g :: String
g = if ((fromInteger 1 :: Integer) == 1)
    then "First branch"
    else "Second branch"
