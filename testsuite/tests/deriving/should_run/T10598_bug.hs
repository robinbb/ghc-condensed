{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE GeneralizedNewtypeDeriving #-}
module Main where

import Prelude (fromInteger)

import Data.Maybe (Maybe(Just))
import Data.Function (($))
import Data.Functor (Functor(fmap))
import Data.Int (Int)
import Text.Show (Show)
import System.IO (IO, print)
import Prelude (Num((+)))

newtype MyMaybe a = MyMaybe (Maybe a)
  deriving (Functor, Show)

main :: IO ()
main = print $ fmap (+1) $ MyMaybe $ Just (10 :: Int)
