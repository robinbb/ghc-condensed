{-# LANGUAGE MagicHash #-}
module Main where

import Control.Monad ((>>))
import Prelude (fromInteger, negate)

import Data.Function (($))
import Data.Int (Int)
import Text.Read (Read, read)
import Text.Show (Show(show))
import System.IO (IO, print)

data T  a = MkT  { runT  :: a, (##)  :: a } deriving (Read, Show)
data T# a = MkT# { runT# :: a, (###) :: a } deriving (Read, Show)

t1, t2 :: T Int
t1 = MkT (-1) 1
t2 = read $ show t1

t1#, t2# :: T# Int
t1# = MkT# (-1) 1
t2# = read $ show t1#

main :: IO ()
main = do
  print t2
  print t2#
