module Main ( main , m) where

import Prelude (fromInteger)

import Data.List (foldr)
import Data.Function (($))
import Data.Foldable (Foldable)
import Data.Int (Int)
import System.IO (IO, print)
import Prelude (Num((+)))

class Foldable f => C f a where
  m :: f a -> a

instance C [] Int where
  m = foldr (+) 0

{-# NOINLINE go #-}
go :: C [] b => b -> Int -> Int
go _ i = foldr (+) 0 [1..i]

main :: IO ()
main = print $ go (0 :: Int) 20000
