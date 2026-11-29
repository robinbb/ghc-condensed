{-# LANGUAGE GADTs #-}

module ShouldCompile where

import Data.Int (Int)

data T a where
  T :: b -> (b->Int) -> a -> T a

f (T b f a) = a

