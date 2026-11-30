{-# LANGUAGE GADTs #-}
module Main where

import Prelude (fromInteger)

import Data.List (foldr)
import Data.Foldable (Foldable)
import Data.Eq (Eq)
import Data.Int (Int)
import System.IO (print)
import Prelude (Num((+)))

data T t a where
  T :: (Foldable t, Eq a) => t a -> T t a

{-# NOINLINE go #-}
go :: T [] a -> Int -> Int
go (T _) i = foldr (+) 0 [1..i]

main = print (go (T [1::Int]) 20000)
