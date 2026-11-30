{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE TypeAbstractions #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE ExistentialQuantification #-}
{-# LANGUAGE PartialTypeSignatures #-}

module Main where

import Prelude (fromInteger)

import Data.Maybe (Maybe(Just, Nothing))
import Data.Int (Int)
import System.IO (print)

f :: Maybe Int -> Int
f (Just @_ x) = x
f Nothing = 0

Just @_ x = Just "hello"

Just @Int y = Just 5

main = do
  print x
