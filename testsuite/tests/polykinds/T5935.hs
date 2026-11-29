{-# LANGUAGE GADTs #-}

module T5935 where

import Data.Bool (Bool)

data SList a where
  SNil :: SList '[]

x :: SList ('[] :: [Bool])
x = SNil
