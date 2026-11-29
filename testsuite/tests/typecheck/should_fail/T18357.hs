{-# LANGUAGE TypeFamilies, GADTs #-}

module T18357 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

type family Star where Star = Type

type W :: Star
type W = T

newtype T where
  MkT :: Int -> W
