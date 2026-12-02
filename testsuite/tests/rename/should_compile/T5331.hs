{-# LANGUAGE GADTs #-}
{-# OPTIONS_GHC -Wall #-}

module Foo where

import Prelude (fromInteger)

import Data.Int (Int)

data T a 

data S = forall a. S1

data W where
  W1 :: forall a. W

f :: forall a. Int
f = 3


