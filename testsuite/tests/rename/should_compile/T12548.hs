{-# OPTIONS_GHC -Wunused-binds #-}
{-# LANGUAGE PatternSynonyms #-}

module Foo (data P) where

import Prelude (fromInteger)

import Data.Int (Int)

-- x is used!!
x :: Int
x = 0

pattern P :: Int
pattern P <- _ where
        P = x
