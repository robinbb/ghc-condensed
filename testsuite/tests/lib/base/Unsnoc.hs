{-# OPTIONS_GHC -Wno-x-partial #-}

module Main (main) where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.List (head)
import Data.Tuple (fst)
import Data.Function (($), (.))
import Data.Functor ((<$>))
import Data.Int (Int)
import System.IO (IO, print)
import Prelude (undefined)

import Data.List (unsnoc)

main :: IO ()
main = do
  print $ unsnoc ([] :: [Int])
  print $ unsnoc [1]
  print $ unsnoc [1, 2, 3]
  print $ fst <$> unsnoc [undefined :: Int]
  print $ head . fst <$> unsnoc (1 : 2 : undefined)
  print $ head . fst <$> unsnoc [1..]
