{-# LANGUAGE GADTs #-}

module T17648 where

import Data.Bool (Bool)
import Data.Int (Int)

data T a where
  A :: T Int
  B :: T Bool

f :: T Int -> ()
f A = ()
