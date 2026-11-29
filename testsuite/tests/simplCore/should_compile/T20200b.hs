{-# LANGUAGE GADTs                  #-}
module T20200b where

import Data.Bool (Bool)
import Data.Char (Char)

import Data.Kind

xrecTuple :: Rec [Bool, Char] -> (Bool, Char)
xrecTuple (a :& (b :& _)) = (a, b)

data Rec :: [Type] -> Type where
  (:&) :: r -> !(Rec rs) -> Rec (r ': rs)
