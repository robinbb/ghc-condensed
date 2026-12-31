{-# LANGUAGE PatternSynonyms #-}

module Foo (data P) where

import Prelude

-- x is used!!
x :: Int
x = 0

pattern P :: Int
pattern P <- _ where
        P = x
